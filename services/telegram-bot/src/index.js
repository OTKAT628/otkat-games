const DEFAULT_MANIFEST_URL = "https://otkat628.github.io/otkat-games/data/products.json";
const PAGE_BASE = "https://otkat628.github.io/otkat-games";
const TELEGRAM_API = "https://api.telegram.org";

function escapeHtml(value = "") {
  return String(value).replace(/[&<>"]/g, (char) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;"
  })[char]);
}

function normalize(value = "") {
  return String(value).toLocaleLowerCase("ru").trim();
}

function findProduct(products, query) {
  const q = normalize(query);
  if (!q) return null;
  return products.find((p) => normalize(p.id) === q)
    || products.find((p) => normalize(p.name) === q)
    || products.find((p) => normalize(p.name).includes(q) || normalize(p.id).includes(q)) || null;
}

function productStatus(product) {
  const labels = {
    planned: "Запланировано",
    prototype: "Прототип",
    beta: "Тестовая версия",
    released: "Релиз"
  };
  return labels[product.status] || product.status || "Статус уточняется";
}

function safeUrl(value, fallback = PAGE_BASE + "/apps/") {
  try {
    const url = new URL(value || fallback, PAGE_BASE);
    if (url.protocol !== "https:" || !["otkat628.github.io", "github.com", "api.github.com"].includes(url.hostname)) return fallback;
    return url.toString();
  } catch {
    return fallback;
  }
}

function productText(product) {
  const platforms = (product.platforms || []).join(", ") || "Платформы уточняются";
  const limitations = product.known_limitations ? "\n\n<b>Важно:</b> " + escapeHtml(product.known_limitations) : "";
  return "<b>" + escapeHtml(product.name) + "</b>\n"
    + escapeHtml(product.summary || "Описание скоро появится.")
    + "\n\n<b>Статус:</b> " + escapeHtml(productStatus(product))
    + "\n<b>Платформы:</b> " + escapeHtml(platforms)
    + limitations;
}

function productKeyboard(product) {
  return { inline_keyboard: [[
    { text: "Страница продукта", url: safeUrl(product.product_url) },
    { text: "Загрузки", url: safeUrl(product.downloads_url) }
  ], [{ text: "← Главное меню", callback_data: "menu" }]] };
}

function mainMenuKeyboard() {
  return { inline_keyboard: [
    [{ text: "📱 Приложения", callback_data: "apps" }, { text: "🎮 Игры", callback_data: "games" }],
    [{ text: "🔎 Поиск", callback_data: "search_help" }, { text: "⬇️ Загрузки", callback_data: "downloads_help" }],
    [{ text: "🌐 OTKAT Store", url: PAGE_BASE + "/apps/" }, { text: "ℹ️ Помощь", callback_data: "help" }]
  ] };
}

async function telegram(env, method, payload) {
  const response = await fetch(TELEGRAM_API + "/bot" + env.BOT_TOKEN + "/" + method, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify(payload)
  });
  if (!response.ok) throw new Error("Telegram API returned HTTP " + response.status);
  const result = await response.json();
  if (!result.ok) throw new Error("Telegram API rejected the request");
  return result;
}

async function loadProducts(env) {
  const url = env.MANIFEST_URL || DEFAULT_MANIFEST_URL;
  const response = await fetch(url, { headers: { accept: "application/json" } });
  if (!response.ok) throw new Error("Catalogue returned HTTP " + response.status);
  const manifest = await response.json();
  if (!manifest || manifest.schema_version !== 1 || !Array.isArray(manifest.products)) {
    throw new Error("Invalid OTKAT product manifest");
  }
  return manifest.products;
}

async function sendText(env, chatId, text, replyMarkup) {
  const payload = { chat_id: chatId, text, parse_mode: "HTML", disable_web_page_preview: true };
  if (replyMarkup) payload.reply_markup = replyMarkup;
  return telegram(env, "sendMessage", payload);
}

async function editText(env, chatId, messageId, text, replyMarkup) {
  return telegram(env, "editMessageText", {
    chat_id: chatId, message_id: messageId, text, parse_mode: "HTML",
    disable_web_page_preview: true, reply_markup: replyMarkup
  });
}

function helpText() {
  return [
    "<b>Команды OTKAT Bot</b>",
    "",
    "/start или /menu — главное меню",
    "/apps — каталог приложений",
    "/games — каталог игр (если опубликован на Store)",
    "/search запрос — поиск по каталогу",
    "/product название — карточка продукта",
    "/downloads название — доступные файлы",
    "/about — о проекте OTKAT",
    "/feedback текст — отправить отзыв (пока покажет инструкцию)",
    "/help — список команд",
    "",
    "Бот показывает только те файлы, которые явно опубликованы в каталоге."
  ].join("\n");
}

async function showCategory(env, chatId, products, category) {
  const items = products.filter((p) => p.category === category).slice(0, 20);
  const label = category === "app" ? "Приложения OTKAT" : "Игры OTKAT";
  if (!items.length) {
    await sendText(env, chatId,
      category === "app"
        ? "Каталог приложений пока пуст. Открой OTKAT Store для проверки."
        : "Каталог игр пока не подключён к публичному манифесту. Как только игры появятся в каталоге Store, они отобразятся здесь.",
      { inline_keyboard: [[{ text: "Открыть OTKAT Store", url: PAGE_BASE + (category === "app" ? "/apps/" : "/games/") }], [{ text: "← Главное меню", callback_data: "menu" }]] });
    return;
  }
  const keyboard = items.map((p) => [{ text: p.name, callback_data: "product:" + p.id }]);
  keyboard.push([{ text: "Открыть полный каталог", url: PAGE_BASE + (category === "app" ? "/apps/" : "/games/") }]);
  keyboard.push([{ text: "← Главное меню", callback_data: "menu" }]);
  await sendText(env, chatId, "<b>" + label + "</b>\nВыбери продукт:", { inline_keyboard: keyboard });
}

async function showProduct(env, chatId, products, id) {
  const product = findProduct(products, id);
  if (!product) {
    await sendText(env, chatId, "Продукт не найден. Попробуй /search и другое название.");
    return;
  }
  await sendText(env, chatId, productText(product), productKeyboard(product));
}

async function handleMessage(env, message) {
  if (!message || !message.chat || !message.text) return;
  const chatId = message.chat.id;
  const text = message.text.trim();
  const [rawCommand, ...args] = text.split(/\s+/);
  const command = rawCommand.split("@")[0].toLowerCase();
  const query = args.join(" ");

  if (command === "/start" || command === "/menu") {
    await sendText(env, chatId,
      "<b>Добро пожаловать в OTKAT!</b>\nОфициальный бот экосистемы OTKAT. Здесь можно находить продукты и открывать их страницы.",
      mainMenuKeyboard());
    return;
  }
  if (command === "/help") { await sendText(env, chatId, helpText(), mainMenuKeyboard()); return; }
  if (command === "/about") {
    await sendText(env, chatId, "<b>OTKAT</b> — экосистема приложений, игр и цифровых сервисов.\n\nОфициальный каталог: " + PAGE_BASE + "/",
      { inline_keyboard: [[{ text: "Открыть сайт", url: PAGE_BASE + "/" }], [{ text: "← Главное меню", callback_data: "menu" }]] });
    return;
  }
  if (command === "/feedback") {
    await sendText(env, chatId, query
      ? "Спасибо за отзыв! Пока автоматическая отправка отзывов команде не подключена. Напиши через контакты на сайте OTKAT."
      : "Чтобы оставить отзыв, используй: <code>/feedback текст сообщения</code>\nПока сообщения не пересылаются администраторам.");
    return;
  }

  let products;
  try { products = await loadProducts(env); }
  catch {
    await sendText(env, chatId, "Каталог временно недоступен. Попробуй позже.", mainMenuKeyboard());
    return;
  }

  if (command === "/apps") { await showCategory(env, chatId, products, "app"); return; }
  if (command === "/games") { await showCategory(env, chatId, products, "game"); return; }

  if (command === "/search" || command === "/product" || command === "/downloads") {
    if (!query) {
      await sendText(env, chatId, "Добавь название или ID. Например: <code>/search camera</code>");
      return;
    }
    const product = findProduct(products, query);
    if (!product) {
      await sendText(env, chatId, "Ничего не найдено по запросу: <b>" + escapeHtml(query) + "</b>\nПопробуй другое название или /apps.");
      return;
    }
    if (command === "/downloads") {
      const releases = (product.releases || []).filter((r) => r.status === "available" && r.url);
      const releaseLines = releases.length
        ? releases.map((r) => "• <b>" + escapeHtml(r.version || "Версия") + "</b> — " + escapeHtml(r.platform || "") + " (" + escapeHtml(r.channel || "release") + ")").join("\n")
        : "Пока нет опубликованных файлов.";
      const buttons = releases.map((r) => [{ text: "Скачать " + (r.platform || "версию"), url: safeUrl(r.url) }]);
      buttons.push([{ text: "Страница загрузок", url: safeUrl(product.downloads_url) }]);
      buttons.push([{ text: "← Главное меню", callback_data: "menu" }]);
      await sendText(env, chatId, "<b>Загрузки: " + escapeHtml(product.name) + "</b>\n\n" + releaseLines, { inline_keyboard: buttons });
      return;
    }
    await sendText(env, chatId, productText(product), productKeyboard(product));
    return;
  }
  await sendText(env, chatId, "Не знаю такую команду. Используй /help.", mainMenuKeyboard());
}

async function handleCallback(env, callback) {
  const data = String(callback.data || "");
  const chatId = callback.message?.chat?.id;
  const messageId = callback.message?.message_id;
  if (!chatId || !messageId) return;
  await telegram(env, "answerCallbackQuery", { callback_query_id: callback.id });
  if (data === "menu") {
    await editText(env, chatId, messageId, "<b>Главное меню OTKAT</b>\nВыбери нужный раздел:", mainMenuKeyboard());
    return;
  }
  if (data === "help") {
    await editText(env, chatId, messageId, helpText(), mainMenuKeyboard());
    return;
  }
  if (data === "search_help" || data === "downloads_help") {
    const usage = data === "search_help" ? "/search название" : "/downloads название";
    await editText(env, chatId, messageId, "Отправь команду отдельным сообщением:\n<code>" + usage + "</code>", mainMenuKeyboard());
    return;
  }
  if (data === "apps" || data === "games" || data.startsWith("product:")) {
    try {
      const products = await loadProducts(env);
      if (data === "apps" || data === "games") await showCategory(env, chatId, products, data === "apps" ? "app" : "game");
      else await showProduct(env, chatId, products, data.slice("product:".length));
    } catch {
      await sendText(env, chatId, "Каталог временно недоступен. Попробуй позже.", mainMenuKeyboard());
    }
  }
}

export default {
  async fetch(request, env) {
    if (request.method !== "POST") return new Response("OTKAT Bot webhook is running.", { status: 200 });
    if (!env.BOT_TOKEN || !env.WEBHOOK_SECRET) return new Response("Bot secrets are not configured.", { status: 503 });
    if (request.headers.get("X-Telegram-Bot-Api-Secret-Token") !== env.WEBHOOK_SECRET) return new Response("Forbidden", { status: 403 });
    let update;
    try { update = await request.json(); } catch { return new Response("Bad Request", { status: 400 }); }
    try {
      if (update.message) await handleMessage(env, update.message);
      if (update.callback_query) await handleCallback(env, update.callback_query);
      return new Response("OK", { status: 200 });
    } catch {
      return new Response("Temporary failure", { status: 500 });
    }
  }
};

export { escapeHtml, findProduct, productText, productStatus, safeUrl, mainMenuKeyboard, helpText };
