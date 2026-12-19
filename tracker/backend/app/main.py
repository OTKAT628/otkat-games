from __future__ import annotations

import asyncio
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from .config import settings
from .db import init_db, save_price, get_history
from .store_sources import UpstreamError, steam_featured, steam_search, steam_details, steam_player_count, epic_free_games

app = FastAPI(title=settings.app_name, version="0.1.0", description="Steam and Epic discovery and analytics API")
app.add_middleware(CORSMiddleware, allow_origins=[x.strip() for x in settings.cors_origins.split(",") if x.strip()], allow_credentials=False, allow_methods=["GET"], allow_headers=["*"])

@app.on_event("startup")
def startup() -> None:
    init_db()

@app.get("/api/health")
def health():
    return {"status": "ok", "service": settings.app_name, "version": "0.1.0"}

@app.get("/api/steam/search")
async def search_steam(q: str = Query(min_length=2, max_length=100), cc: str = "us", l: str = "english"):
    try:
        return {"items": await steam_search(q, cc, l), "source": "Steam Store search"}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/steam/featured")
async def featured_steam(cc: str = "us", l: str = "english"):
    try:
        return {"categories": await steam_featured(cc, l), "source": "Steam Store featured categories"}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/steam/game/{appid}")
async def steam_game(appid: int, cc: str = "us", l: str = "english"):
    try:
        game = await steam_details(appid, cc, l)
        if not game:
            raise HTTPException(404, "Steam app not found or unavailable in this region")
        price = game.get("price_overview") or {}
        save_price("steam", str(appid), cc.lower(), price.get("currency"), price.get("final"), price.get("initial"), price.get("discount_percent"))
        return {"game": game, "price_history": get_history("steam", str(appid), cc.lower()), "history_note": "History starts when OTKAT first records this game's price."}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/steam/game/{appid}/regions")
async def steam_region_prices(appid: int):
    regions = [("ru", "russian"), ("kz", "english"), ("us", "english"), ("eu", "english")]
    try:
        async def load(cc: str, language: str):
            item = await steam_details(appid, cc, language)
            if not item:
                return {"country": cc.upper(), "available": False}
            p = item.get("price_overview") or {}
            save_price("steam", str(appid), cc, p.get("currency"), p.get("final"), p.get("initial"), p.get("discount_percent"))
            return {"country": cc.upper(), "available": bool(p), "currency": p.get("currency"), "final": p.get("final"), "initial": p.get("initial"), "discount_percent": p.get("discount_percent"), "formatted": p.get("final_formatted")}
        return {"appid": appid, "regions": await asyncio.gather(*(load(cc, language) for cc, language in regions)), "note": "Availability and prices are returned by Steam Store for each region; unavailable regions are not inferred."}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/steam/game/{appid}/players")
async def steam_players(appid: int):
    try:
        count = await steam_player_count(appid)
        return {"appid": appid, "current_players": count, "source": "Steam Web API", "note": "Unavailable means the official endpoint did not return a count."}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/epic/free")
async def epic_free(country: str = "US", locale: str = "en-US"):
    try:
        return {"items": await epic_free_games(country, locale), "source": "Epic Games Store promotions feed", "note": "Confirm region, dates and final price on Epic Games Store before claiming."}
    except UpstreamError as exc:
        raise HTTPException(502, str(exc))

@app.get("/api/price-history/{platform}/{game_id}")
def price_history(platform: str, game_id: str, cc: str = "us"):
    if platform not in ("steam", "epic"):
        raise HTTPException(400, "platform must be steam or epic")
    return {"items": get_history(platform, game_id, cc.lower()), "note": "Only OTKAT-observed snapshots are available; this is not complete historical pricing."}

@app.get("/api/account/status")
def account_status():
    return {
        "steam": {"connected": False, "available": False, "reason": "Steam account linking requires a supported authorized sign-in flow and configured credentials."},
        "epic": {"connected": False, "available": False, "reason": "Epic account linking requires approved OAuth client configuration and scopes."},
        "note": "Never submit store passwords, session cookies, or Steam Guard codes to OTKAT."
    }
