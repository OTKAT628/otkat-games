from __future__ import annotations

from typing import Any
import httpx

STEAM_FEATURED = "https://store.steampowered.com/api/featuredcategories/"
STEAM_DETAILS = "https://store.steampowered.com/api/appdetails"
STEAM_SEARCH = "https://store.steampowered.com/api/storesearch/"
STEAM_PLAYERS = "https://api.steampowered.com/ISteamUserStats/GetNumberOfCurrentPlayers/v1/"
EPIC_FREE = "https://store-site-backend-static.ak.epicgames.com/freeGamesPromotions"

class UpstreamError(RuntimeError):
    pass

async def _get_json(url: str, params: dict[str, Any] | None = None) -> Any:
    try:
        async with httpx.AsyncClient(timeout=15, follow_redirects=True, headers={"User-Agent": "OTKAT-Games-Tracker/0.1"}) as client:
            response = await client.get(url, params=params)
            response.raise_for_status()
            return response.json()
    except (httpx.HTTPError, ValueError) as exc:
        raise UpstreamError(f"Upstream store request failed: {exc}") from exc

async def steam_featured(country: str = "us", language: str = "english") -> dict[str, Any]:
    data = await _get_json(STEAM_FEATURED, {"cc": country.lower(), "l": language})
    return data if isinstance(data, dict) else {}

async def steam_search(term: str, country: str = "us", language: str = "english") -> list[dict[str, Any]]:
    data = await _get_json(STEAM_SEARCH, {"term": term, "cc": country.lower(), "l": language})
    return data.get("items", []) if isinstance(data, dict) else []

async def steam_details(appid: int, country: str = "us", language: str = "english") -> dict[str, Any] | None:
    data = await _get_json(STEAM_DETAILS, {"appids": appid, "cc": country.lower(), "l": language})
    item = data.get(str(appid), {}) if isinstance(data, dict) else {}
    if item.get("success") and isinstance(item.get("data"), dict):
        return item["data"]
    return None

async def steam_player_count(appid: int) -> int | None:
    data = await _get_json(STEAM_PLAYERS, {"appid": appid})
    try:
        return int(data["response"]["player_count"])
    except (KeyError, TypeError, ValueError):
        return None

async def epic_free_games(country: str = "US", locale: str = "en-US") -> list[dict[str, Any]]:
    data = await _get_json(EPIC_FREE, {"country": country.upper(), "locale": locale, "allowCountries": country.upper()})
    elements = (
        data.get("data", {}).get("Catalog", {}).get("searchStore", {}).get("elements", [])
        if isinstance(data, dict) else []
    )
    games: list[dict[str, Any]] = []
    for item in elements:
        promotions = item.get("promotions") or {}
        current = promotions.get("promotionalOffers") or []
        upcoming = promotions.get("upcomingPromotionalOffers") or []
        active_offers = [offer for group in current for offer in group.get("promotionalOffers", [])]
        next_offers = [offer for group in upcoming for offer in group.get("promotionalOffers", [])]
        if not active_offers and not next_offers:
            continue
        price = item.get("price", {}).get("totalPrice", {})
        games.append({
            "id": item.get("id"),
            "title": item.get("title"),
            "description": item.get("description"),
            "slug": item.get("productSlug") or item.get("urlSlug"),
            "url": ("https://store.epicgames.com/p/" + str(item.get("productSlug") or item.get("urlSlug") or "")),
            "image": next((im.get("url") for im in item.get("keyImages", []) if im.get("type") in ("OfferImageWide", "DieselStoreFrontWide", "Thumbnail")), None),
            "original_price": price.get("originalPrice"),
            "discount_price": price.get("discountPrice"),
            "currency": price.get("currencyCode"),
            "active_offers": active_offers,
            "upcoming_offers": next_offers,
            "status": "free_now" if active_offers else "upcoming",
        })
    return games
