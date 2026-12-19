import { useEffect, useState } from "react";
import { Area, AreaChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { Globe2, RefreshCw, TrendingDown } from "lucide-react";

type Snapshot = { observed_at: string; currency?: string | null; price_minor?: number | null; regular_minor?: number | null; discount_percent?: number | null };
type Region = { country: string; available: boolean; currency?: string; final?: number; initial?: number; discount_percent?: number; formatted?: string };

const API = import.meta.env.VITE_API_BASE_URL || "http://127.0.0.1:8000";

export default function GameInsights({ appId, history }: { appId: number; history: Snapshot[] }) {
  const [regions, setRegions] = useState<Region[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  async function loadRegions() {
    setLoading(true); setError("");
    try {
      const response = await fetch(`${API}/api/steam/game/${appId}/regions`);
      if (!response.ok) throw new Error("Не удалось получить региональные цены");
      const data = await response.json();
      setRegions(data.regions || []);
    } catch (e) { setError(e instanceof Error ? e.message : "Ошибка загрузки"); }
    finally { setLoading(false); }
  }

  useEffect(() => { void loadRegions(); }, [appId]);

  const chartData = history.map((item) => ({
    date: new Date(item.observed_at).toLocaleDateString("ru-RU", { day: "2-digit", month: "short" }),
    price: item.price_minor == null ? null : item.price_minor / 100,
    currency: item.currency || ""
  }));

  return <section className="insights-grid">
    <article className="insight-panel">
      <div className="insight-heading"><div><small>OTKAT PRICE MONITOR</small><h3>История наблюдений</h3></div><TrendingDown/></div>
      {chartData.length > 1 ? <div className="price-chart"><ResponsiveContainer width="100%" height={220}>
        <AreaChart data={chartData}><defs><linearGradient id="priceFill" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stopColor="#e8c93e" stopOpacity={0.28}/><stop offset="95%" stopColor="#e8c93e" stopOpacity={0}/></linearGradient></defs>
          <CartesianGrid stroke="#34323a" strokeDasharray="3 3"/><XAxis dataKey="date" stroke="#8e8b95" tick={{fontSize:10}}/><YAxis stroke="#8e8b95" tick={{fontSize:10}}/><Tooltip contentStyle={{background:"#1b1a20",border:"1px solid #444",borderRadius:8}}/>
          <Area type="monotone" dataKey="price" stroke="#e8c93e" fill="url(#priceFill)" connectNulls name="Цена"/></AreaChart>
      </ResponsiveContainer></div> : <p className="muted">{chartData.length === 1 ? "Есть одно наблюдение. График появится после следующих обновлений цены." : "История начнёт формироваться после первых наблюдений OTKAT. Старые цены задним числом не выдумываются."}</p>}
      <small className="muted">Сохранено наблюдений: {history.length}. Это история с момента первого сбора OTKAT, а не полный архив магазина.</small>
    </article>
    <article className="insight-panel">
      <div className="insight-heading"><div><small>REGIONAL PRICE CHECK</small><h3>Цены по регионам</h3></div><Globe2/></div>
      <button className="refresh-regions" onClick={loadRegions} disabled={loading}><RefreshCw size={14}/>{loading ? "Обновление…" : "Обновить цены"}</button>
      {error && <p className="error">{error}</p>}
      <div className="region-list">{regions.map((region) => <div className="region-row" key={region.country}><b>{region.country}</b><span>{region.available ? (region.formatted || "Цена не опубликована") : "Недоступно в регионе"}</span>{region.discount_percent ? <em>-{region.discount_percent}%</em> : <i>—</i>}</div>)}</div>
      <small className="muted">Региональные значения запрашиваются у Steam. Различия валют и доступности учитываются отдельно.</small>
    </article>
  </section>;
}
