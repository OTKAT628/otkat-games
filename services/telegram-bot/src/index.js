const DEFAULT_MANIFEST_URL = "https://otkat628.github.io/otkat-games/data/products.json";
const PAGE_BASE = "https://otkat628.github.io/otkat-games";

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
  const productUrl = new URL(product.product_url, PAGE_BASE).toString();
  const downloadsUrl = new URL(product.downloads_url, PAGE_BASE).toString();
  return { inline_keyboard: [[
    { text: "Страница приложения", url: productUrl },
    { text: "Загрузки", url: downloadsUrl }
  ]] };
}

async function telegram(env, method, payload) {
  const response = await fetch("https://api.telegram.org/bot" + env.BOT_TOKEN + "/" + method, {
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
  const payload = {
    chat_id: chatId,
    text,
    parse_mode: "HTML",
    disable_web_page_preview: true
  };
  if (replyMarkup) payload.reply_markup = replyMarkup;
  return telegram(env, "sendMessage", payload);
}

function helpText() {
  return [
    "<b>OTKAT Bot</b> — каталог приложений и игр OTKAT.",
    "",
    "/apps — список продуктов",
    "/search запрос — найти приложение",
    "/product ID — информация о продукте",
    "/downloads ID — доступные загрузки",
    "/help — помощь",
    "",
    "Тестовые сборки могут иметь ограничения. Проверяй статус и описание перед установкой."
  ].join("\n");
}

async function handleMessage(env, message) {
  if (!message || !message.chat || !message.text) return;
  const chatId = message.chat.id;
  const text = message.text.trim();
  const [rawCommand, ...args] = text.split(/\s+/);
  const command = rawCommand.split("@")[0].toLowerCase();
  const query = args.join(" ");

  if (command === "/start") {
    await sendText(env, chatId,
      "<b>Добро пожаловать в OTKAT!</b>\nЗдесь можно искать приложения, узнавать о версиях и открывать страницы загрузок.\n\n" + helpText(),
      { inline_keyboard: [[{ text: "Открыть OTKAT Store", url: PAGE_BASE + "/apps/" }]] });
    return;
  }
  if (command === "/help") {
    await sendText(env, chatId, helpText());
    return;
  }

  let products;
  try {
    products = await loadProducts(env);
  } catch {
    await sendText(env, chatId, "Каталог временно недоступен. Попробуй немного позже.");
    return;
  }

  if (command === "/apps") {
    const list = products.filter((p) => p.category === "app").slice(0, 12);
    const keyboard = list.map((p) => [{
      text: p.name,
      url: new URL(p.product_url, PAGE_BASE).toString()
    }]);
    keyboard.push([{ text: "Полный каталог", url: PAGE_BASE + "/apps/" }]);
    await sendText(env, chatId,
      "<b>Приложения OTKAT</b>\nВыбери продукт, чтобы открыть его страницу.",
      { inline_keyboard: keyboard });
    return;
  }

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
      const buttons = releases.map((r) => [{ text: "Скачать " + (r.platform || "версию"), url: r.url }]);
      buttons.push([{ text: "Страница загрузок", url: new URL(product.downloads_url, PAGE_BASE).toString() }]);
      await sendText(env, chatId, "<b>Загрузки: " + escapeHtml(product.name) + "</b>\n\n" + releaseLines, { inline_keyboard: buttons });
      return;
    }
    await sendText(env, chatId, productText(product), productKeyboard(product));
    return;
  }

  await sendText(env, chatId, "Не знаю такую команду. Используй /help.");
}

export default {
  async fetch(request, env) {
    if (request.method !== "POST") {
      return new Response("OTKAT Bot webhook is running.", { status: 200 });
    }
    if (!env.BOT_TOKEN || !env.WEBHOOK_SECRET) {
      return new Response("Bot secrets are not configured.", { status: 503 });
    }
    const suppliedSecret = request.headers.get("X-Telegram-Bot-Api-Secret-Token");
    if (suppliedSecret !== env.WEBHOOK_SECRET) {
      return new Response("Forbidden", { status: 403 });
    }
    let update;
    try {
      update = await request.json();
    } catch {
      return new Response("Bad Request", { status: 400 });
    }
    try {
      if (update.message) await handleMessage(env, update.message);
      return new Response("OK", { status: 200 });
    } catch {
      return new Response("Temporary failure", { status: 500 });
    }
  }
};

export { escapeHtml, findProduct, productText, productStatus };
