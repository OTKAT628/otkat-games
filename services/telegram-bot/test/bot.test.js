import test from "node:test";
import assert from "node:assert/strict";
import { escapeHtml, findProduct, productStatus, productText } from "../src/index.js";

const products = [
  { id: "otkat-pro-camera", name: "OTKAT Pro Camera", status: "beta", platforms: ["Android"], summary: "Camera app", known_limitations: "Debug build only" },
  { id: "otkat-games-tracker", name: "OTKAT Games Tracker", status: "prototype", platforms: ["Web"], summary: "Game price tracker" }
];

test("finds product by id and partial localized name", () => {
  assert.equal(findProduct(products, "otkat-pro-camera").id, "otkat-pro-camera");
  assert.equal(findProduct(products, "camera").id, "otkat-pro-camera");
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
