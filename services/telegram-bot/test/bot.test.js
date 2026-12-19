import test from "node:test";
import assert from "node:assert/strict";
import {
  escapeHtml, findProduct, productStatus, productText, safeUrl,
  mainMenuKeyboard, helpText
} from "../src/index.js";

const products = [
  { id: "pro-camera", name: "OTKAT Pro Camera", status: "beta", platforms: ["Android"], summary: "Camera app", known_limitations: "Debug build only" },
  { id: "games-tracker", name: "OTKAT Games Tracker", status: "prototype", platforms: ["Web"], summary: "Game price tracker" }
];

test("finds product by id and partial localized name", () => {
  assert.equal(findProduct(products, "pro-camera").id, "pro-camera");
  assert.equal(findProduct(products, "camera").id, "pro-camera");
  assert.equal(findProduct(products, "not-existing"), null);
});

test("escapes untrusted text for Telegram HTML", () => {
  assert.equal(escapeHtml('<script a="b">'), "&lt;script a=&quot;b&quot;&gt;");
});

test("formats status and product information", () => {
  assert.equal(productStatus(products[0]), "Тестовая версия");
  const rendered = productText(products[0]);
  assert.match(rendered, /OTKAT Pro Camera/);
  assert.match(rendered, /Debug build only/);
});

test("only allows trusted HTTPS destinations", () => {
  assert.equal(safeUrl("/otkat-games/apps/pro-camera/"), "https://otkat628.github.io/otkat-games/apps/pro-camera/");
  assert.equal(safeUrl("javascript:alert(1)"), "https://otkat628.github.io/otkat-games/apps/");
  assert.equal(safeUrl("https://example.com/file.apk"), "https://otkat628.github.io/otkat-games/apps/");
});

test("main menu exposes the core sections", () => {
  const keyboard = mainMenuKeyboard();
  const labels = keyboard.inline_keyboard.flat().map((button) => button.text);
  assert.ok(labels.includes("📱 Приложения"));
  assert.ok(labels.includes("🎮 Игры"));
  assert.ok(labels.includes("ℹ️ Помощь"));
});

test("help lists all currently implemented commands", () => {
  const help = helpText();
  for (const command of ["/start", "/apps", "/games", "/search", "/product", "/downloads", "/about", "/feedback"]) {
    assert.ok(help.includes(command));
  }
});
