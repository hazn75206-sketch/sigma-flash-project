#!/usr/bin/env node
// Membuat akun admin Firebase Auth + dokumen admins/{uid} (role: admin).
// Prasyarat: Email/Password sudah diaktifkan di Firebase Console > Authentication.
// Jalankan: node seed_admin.mjs --email admin@email.com --password rahasia123

import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const PROJECT_ID = "sigma-server-27157";
const API_KEY = "AIzaSyDRwemsiHGtOTp5kVbl8t265rdtbgie7tc";
const CLIENT_ID = "563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com";
const CLIENT_SECRET = "j9iVZfS8kkCEFUPaAeJV0sAi";

function arg(name) {
  const i = process.argv.indexOf("--" + name);
  return i >= 0 ? process.argv[i + 1] : "";
}

const email = arg("email");
const password = arg("password");
if (!email || !password) {
  console.error("Pakai: node seed_admin.mjs --email <email> --password <password>");
  process.exit(1);
}

function tokenDariCli() {
  const file = path.join(os.homedir(), ".config/configstore/firebase-tools.json");
  const cfg = JSON.parse(fs.readFileSync(file, "utf8"));
  return cfg.tokens.refresh_token;
}

async function aksesToken() {
  const body = new URLSearchParams({
    client_id: CLIENT_ID,
    client_secret: CLIENT_SECRET,
    refresh_token: tokenDariCli(),
    grant_type: "refresh_token",
  });
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
  });
  const j = await r.json();
  if (!j.access_token) throw new Error("Gagal ambil token CLI: " + JSON.stringify(j));
  return j.access_token;
}

async function authAdmin() {
  const signup = await fetch(
    `https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${API_KEY}`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password, returnSecureToken: true }),
    },
  );
  const su = await signup.json();
  if (su.localId) return su.localId;
  if (su.error && su.error.message === "EMAIL_EXISTS") {
    const login = await fetch(
      `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${API_KEY}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password, returnSecureToken: true }),
      },
    );
    const li = await login.json();
    if (li.localId) return li.localId;
    throw new Error("Akun ada tapi password salah: " + JSON.stringify(li.error || li));
  }
  throw new Error("Gagal buat akun admin: " + JSON.stringify(su.error || su));
}

async function tulisAdmin(uid, oauth) {
  const url = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/admins/${uid}`;
  const r = await fetch(url, {
    method: "PATCH",
    headers: {
      Authorization: "Bearer " + oauth,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      fields: {
        role: { stringValue: "admin" },
        email: { stringValue: email },
      },
    }),
  });
  const j = await r.json();
  if (!r.ok) throw new Error("Gagal tulis admins/{uid}: " + JSON.stringify(j));
  return j;
}

try {
  const oauth = await aksesToken();
  const uid = await authAdmin();
  await tulisAdmin(uid, oauth);
  console.log("OK. Admin siap:");
  console.log("  email :", email);
  console.log("  uid   :", uid);
  console.log("Login panel: https://sigma-server-27157.web.app");
} catch (e) {
  console.error("ERROR:", e.message);
  console.error("Pastikan Email/Password sudah diaktifkan di Firebase Console > Authentication.");
  process.exit(1);
}
