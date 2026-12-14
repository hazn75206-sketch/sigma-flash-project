import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import {
  getAuth,
  signInWithEmailAndPassword,
  signOut,
  onAuthStateChanged,
  updatePassword,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import {
  getFirestore,
  doc,
  getDoc,
  collection,
  getDocs,
  query,
  limit,
  where,
  updateDoc,
  setDoc,
  addDoc,
  deleteDoc,
  serverTimestamp,
  increment,
  arrayUnion,
  arrayRemove,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";

const firebaseConfig = {
  apiKey: "AIzaSyDRwemsiHGtOTp5kVbl8t265rdtbgie7tc",
  authDomain: "sigma-server-27157.firebaseapp.com",
  projectId: "sigma-server-27157",
  appId: "1:97126971445:web:155860b85f9cf27881197c",
};

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

const UNLOCKS = [
  "banner", "avatar", "pengaturan", "misi", "event", "toko",
  "pass", "chat", "hero", "senjata", "brankas", "surat", "rank",
  "papan", "fo", "lone_wolf", "training", "pvp", "tdm", "fo_rank", "dev",
];

const UNLOCK_DEFAULT = {
  banner: true, avatar: true, pengaturan: true, misi: true, event: true, toko: true,
  pass: true, chat: false, hero: true, senjata: true, brankas: true, surat: true,
  rank: false, papan: true, fo: true, lone_wolf: true, training: true,
  pvp: true, tdm: true, fo_rank: true, dev: false,
};

let globalCfg = {};

function globalDefaults() {
  const d = (globalCfg && globalCfg.unlocks_bawaan) || {};
  return { ...UNLOCK_DEFAULT, ...d };
}

function effectiveUnlock(p, key) {
  const u = (p && p.data && p.data.unlocks) || {};
  if (Object.prototype.hasOwnProperty.call(u, key)) return !!u[key];
  return !!globalDefaults()[key];
}

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({
  "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
}[c]));
const idTeks = (v) => {
  const n = Number(v || 0);
  return n > 0 ? String(n).padStart(2, "0") : "--";
};

let players = [];
let selected = null;
let isAdmin = false;

function toast(msg) {
  const t = $("toast");
  t.textContent = msg;
  t.hidden = false;
  clearTimeout(toast._t);
  toast._t = setTimeout(() => { t.hidden = true; }, 2200);
}

function setMsg(msg) {
  $("loginMsg").textContent = msg || "";
}

async function isAdminUser(user) {
  const snap = await getDoc(doc(db, "admins", user.uid));
  return snap.exists() && snap.data().role === "admin";
}

async function logAction(action, target, detail) {
  try {
    await addDoc(collection(db, "logs"), {
      actor: auth.currentUser ? auth.currentUser.uid : "",
      actorEmail: auth.currentUser ? auth.currentUser.email : "",
      action,
      target,
      detail: JSON.stringify(detail ?? {}),
      ts: serverTimestamp(),
    });
  } catch (_) {
  }
}

async function loadPlayers() {
  const snap = await getDocs(query(collection(db, "players"), limit(500)));
  players = snap.docs.map((d) => ({ id: d.id, data: d.data() }));
  players.sort((a, b) => String(a.data.nama || "").localeCompare(String(b.data.nama || "")));
  renderPlayers();
}

function renderPlayers() {
  const q = $("search").value.trim().toLowerCase();
  const list = players.filter((p) => {
    if (!q) return true;
    return String(p.data.nama || "").toLowerCase().includes(q)
      || p.id.toLowerCase().includes(q)
      || idTeks(p.data.id_pemain).includes(q)
      || String(p.data.id_pemain || "").includes(q);
  });
  $("players").innerHTML = list.map((p) => `
    <div class="player ${selected && selected.id === p.id ? "active" : ""}" data-id="${esc(p.id)}" role="button" tabindex="0">
      <span>
        ${esc(p.data.nama || "(tanpa nama)")}
        <small>ID ${esc(idTeks(p.data.id_pemain))} &middot; ${esc(p.id)}</small>
      </span>
      <span class="player-actions">
        <span>Lv.${esc(p.data.level ?? 1)}</span>
        <button class="trash" data-del="${esc(p.id)}" title="Hapus akun" aria-label="Hapus akun">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 3h6l1 2h4v2H4V5h4l1-2zm-3 6h12l-1 12H7L6 9zm3 2v8h2v-8H9zm4 0v8h2v-8h-2z"/></svg>
        </button>
      </span>
    </div>
  `).join("") || '<p class="muted">Belum ada pemain.</p>';

  $("players").querySelectorAll(".player").forEach((row) => {
    const pilih = () => {
      const p = players.find((x) => x.id === row.dataset.id);
      if (p) selectPlayer(p);
    };
    row.addEventListener("click", pilih);
    row.addEventListener("keydown", (e) => {
      if (e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        pilih();
      }
    });
  });

  $("players").querySelectorAll(".trash").forEach((btn) => {
    btn.addEventListener("click", (e) => {
      e.stopPropagation();
      const p = players.find((x) => x.id === btn.dataset.del);
      if (p) hapusPemain(p);
    });
  });
}

function selectPlayer(p) {
  selected = p;
  renderPlayers();
  renderDetail();
}

function currencyRow(label, key, value) {
  return `
    <div class="inline" style="margin-bottom:8px">
      <span style="width:70px">${label}</span>
      <input id="f_${key}" type="number" value="${esc(value ?? 0)}">
      <button class="small" data-cur="${key}" data-op="set">Set</button>
      <button class="small ok" data-cur="${key}" data-op="add">+ Tambah</button>
    </div>`;
}

function renderDetail() {
  if (!selected) {
    $("detail").innerHTML = '<p class="muted">Pilih pemain dari daftar.</p>';
    return;
  }
  const d = selected.data || {};
  const item = d.item || {};
  const milik = Array.isArray(d.milik) ? d.milik : [];

  const unlockHtml = UNLOCKS.map((k) => `
    <label><input type="checkbox" data-unlock="${k}" ${effectiveUnlock(selected, k) ? "checked" : ""}> ${k}</label>
  `).join("");

  const itemHtml = Object.keys(item).length
    ? Object.keys(item).map((k) => `<span class="chip">${esc(k)} x${esc(item[k])}<button data-item-del="${esc(k)}">x</button></span>`).join("")
    : '<span class="muted">Belum ada item.</span>';

  const milikHtml = milik.length
    ? milik.map((m) => `<span class="chip">${esc(m)}<button data-milik-del="${esc(m)}">x</button></span>`).join("")
    : '<span class="muted">Belum ada koleksi.</span>';

  $("detail").innerHTML = `
    <h2>${esc(d.nama || "(tanpa nama)")}</h2>
    <p class="muted">ID: ${esc(idTeks(d.id_pemain))} &middot; UID: ${esc(selected.id)}${d.banned ? ' &middot; <b style="color:#ef4444">BANNED</b>' : ""}</p>

    <div class="grid2">
      <label>Nama <input id="f_nama" value="${esc(d.nama || "")}"></label>
      <label>Level <input id="f_level" type="number" value="${esc(d.level ?? 1)}"></label>
      <label>Exp <input id="f_exp" type="number" value="${esc(d.exp ?? 0)}"></label>
      <label style="display:flex;align-items:center;gap:8px;margin-top:20px">
        <input id="f_banned" type="checkbox" style="width:auto" ${d.banned ? "checked" : ""}> Banned
      </label>
      <label style="display:flex;align-items:center;gap:8px;margin-top:20px">
        <input id="f_v" type="checkbox" style="width:auto" ${d.verifikasi ? "checked" : ""}> Lencana V
      </label>
    </div>
    <button id="btnProfil" class="ok small">Simpan nama / level / exp / ban / V</button>

    <div class="section">
      <h3>ID Pemain</h3>
      <div class="inline">
        <input id="f_idpemain" type="number" min="1" value="${esc(d.id_pemain ?? 0)}">
        <button id="btnSetId" class="small ok">Set ID</button>
        <button id="btnId01" class="small">Jadikan 01</button>
        <button id="btnHapusPemain" class="small danger">Hapus akun</button>
      </div>
      <p class="muted">ID 01 dipakai admin. ID lain harus unik.</p>
    </div>

    <div class="section">
      <h3>Mata uang</h3>
      ${currencyRow("Emas", "emas", d.emas)}
      ${currencyRow("Token", "token", d.token)}
      ${currencyRow("Berlian", "berlian", d.berlian)}
    </div>

    <div class="section">
      <h3>Fitur (unlock)</h3>
      <div class="unlocks">${unlockHtml}</div>
      <div class="inline" style="margin-top:10px">
        <button id="btnUnlockAll" class="small ok">Buka semua</button>
        <button id="btnLockAll" class="small ghost">Kunci semua</button>
      </div>
    </div>

    <div class="section">
      <h3>Item</h3>
      <div class="inline" style="margin-bottom:10px">
        <input id="f_itemKey" placeholder="kode item" style="width:170px">
        <input id="f_itemN" type="number" value="1" style="width:90px">
        <button id="btnItem" class="small ok">Tambah</button>
      </div>
      <div class="chips">${itemHtml}</div>
    </div>

    <div class="section">
      <h3>Koleksi / outfit</h3>
      <div class="inline" style="margin-bottom:10px">
        <input id="f_milik" placeholder="nama outfit / skin" style="width:200px">
        <button id="btnMilik" class="small ok">Tambah</button>
      </div>
      <div class="chips">${milikHtml}</div>
    </div>

    <div class="section">
      <h3>Statistik</h3>
      <div class="stat"><span>Total main</span><span>${esc(d.total_main ?? 0)}</span></div>
      <div class="stat"><span>Total kill</span><span>${esc(d.total_kill ?? 0)}</span></div>
      <div class="stat"><span>Total tumbang</span><span>${esc(d.total_tumbang ?? 0)}</span></div>
      <div class="stat"><span>Kill terbaik</span><span>${esc(d.kill_terbaik ?? 0)}</span></div>
      <div class="stat"><span>Total menit</span><span>${esc(d.total_menit ?? 0)}</span></div>
    </div>
  `;

  bindDetail(d);
}

function bindDetail(d) {
  $("btnProfil").addEventListener("click", () => {
    const fields = {
      nama: $("f_nama").value.trim(),
      level: Number($("f_level").value) || 1,
      exp: Number($("f_exp").value) || 0,
      banned: $("f_banned").checked,
      verifikasi: $("f_v").checked,
    };
    apply(fields);
  });

  $("btnSetId").addEventListener("click", () => setIdPemain(Number($("f_idpemain").value)));
  $("btnId01").addEventListener("click", () => setIdPemain(1));
  $("btnHapusPemain").addEventListener("click", () => hapusPemain(selected));

  document.querySelectorAll("[data-cur]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const key = btn.dataset.cur;
      const op = btn.dataset.op;
      const n = Number($("f_" + key).value) || 0;
      apply(op === "add" ? { [key]: increment(n) } : { [key]: n });
    });
  });

  document.querySelectorAll("[data-unlock]").forEach((cb) => {
    cb.addEventListener("change", () => {
      const u = { ...(selected.data.unlocks || {}) };
      u[cb.dataset.unlock] = cb.checked;
      apply({ unlocks: u });
    });
  });

  $("btnUnlockAll").addEventListener("click", () => {
    const u = {};
    UNLOCKS.forEach((k) => { u[k] = true; });
    apply({ unlocks: u });
  });

  $("btnLockAll").addEventListener("click", () => {
    const u = {};
    UNLOCKS.forEach((k) => { u[k] = false; });
    apply({ unlocks: u });
  });

  $("btnItem").addEventListener("click", () => {
    const key = $("f_itemKey").value.trim();
    const n = Number($("f_itemN").value) || 0;
    if (!key || !n) return;
    const item = { ...(selected.data.item || {}) };
    item[key] = (Number(item[key]) || 0) + n;
    apply({ item });
  });

  document.querySelectorAll("[data-item-del]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const item = { ...(selected.data.item || {}) };
      delete item[btn.dataset.itemDel];
      apply({ item });
    });
  });

  $("btnMilik").addEventListener("click", () => {
    const name = $("f_milik").value.trim();
    if (!name) return;
    apply({ milik: arrayUnion([name]) });
  });

  document.querySelectorAll("[data-milik-del]").forEach((btn) => {
    btn.addEventListener("click", () => {
      apply({ milik: arrayRemove([btn.dataset.milikDel]) });
    });
  });
}

async function apply(fields) {
  if (!selected) return;
  try {
    fields.admin_rev = increment(1);
    fields.updated_at = Date.now();
    await updateDoc(doc(db, "players", selected.id), fields);
    await logAction("update", selected.id, fields);
    await reloadSelected();
    await loadPlayers();
    toast("Tersimpan");
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  }
}

async function reloadSelected() {
  if (!selected) return;
  const snap = await getDoc(doc(db, "players", selected.id));
  if (snap.exists()) {
    selected = { id: snap.id, data: snap.data() };
    renderDetail();
  }
}

async function setIdPemain(n) {
  if (!selected || !isAdmin) return;
  n = Math.trunc(Number(n));
  if (!Number.isFinite(n) || n < 1 || n > 9999) {
    toast("ID harus 1-9999");
    return;
  }
  if (Number(selected.data.id_pemain || 0) === n) {
    toast("ID sudah " + idTeks(n));
    return;
  }
  const lain = players.find((p) => p.id !== selected.id && Number(p.data.id_pemain || 0) === n);
  if (lain) {
    const nama = lain.data.nama || lain.id;
    if (!confirm(`ID ${idTeks(n)} dipakai ${nama}. Lepas ID itu dari pemain tersebut?`)) return;
    try {
      await updateDoc(doc(db, "players", lain.id), {
        id_pemain: 0,
        admin_rev: increment(1),
        updated_at: Date.now(),
      });
      lain.data.id_pemain = 0;
    } catch (e) {
      toast("Gagal melepas ID: " + (e.message || e));
      return;
    }
  }
  try {
    await updateDoc(doc(db, "players", selected.id), {
      id_pemain: n,
      admin_rev: increment(1),
      updated_at: Date.now(),
    });
    selected.data.id_pemain = n;
    try {
      const c = await getDoc(doc(db, "config", "id_pemain"));
      const maks = Math.max(Number(c.data()?.nilai || 0), n);
      await setDoc(doc(db, "config", "id_pemain"), { nilai: maks }, { merge: true });
    } catch (_) {
    }
    await logAction("set_id", selected.id, { id_pemain: n });
    await reloadSelected();
    await loadPlayers();
    toast("ID diubah ke " + idTeks(n));
  } catch (e) {
    toast("Gagal set ID: " + (e.message || e));
  }
}

async function resetSemuaV() {
  if (!isAdmin) return;
  if (!confirm("Reset Lencana V untuk semua pemain?")) return;
  const btn = $("btnResetV");
  btn.disabled = true;
  try {
    const snap = await getDocs(query(collection(db, "players"), limit(500)));
    let n = 0;
    for (const d of snap.docs) {
      if (!d.data().verifikasi) continue;
      await updateDoc(d.ref, {
        verifikasi: false,
        admin_rev: increment(1),
        updated_at: Date.now(),
      });
      await logAction("reset_v", d.id, {});
      n += 1;
    }
    await loadPlayers();
    toast(`V direset (${n} pemain).`);
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  } finally {
    btn.disabled = false;
  }
}

async function hapusLogsUntuk(uid) {
  try {
    const snap = await getDocs(query(collection(db, "logs"), where("target", "==", uid), limit(500)));
    await Promise.all(snap.docs.map((d) => deleteDoc(d.ref)));
  } catch (_) {
    try {
      const snap = await getDocs(query(collection(db, "logs"), limit(500)));
      const buang = snap.docs.filter((d) => String(d.data().target || "") === uid);
      await Promise.all(buang.map((d) => deleteDoc(d.ref)));
    } catch (_) {
    }
  }
}

async function hapusPemain(p) {
  if (!p || !isAdmin) return;
  const nama = p.data?.nama || p.id;
  const id = idTeks(p.data?.id_pemain);
  if (!confirm(`Hapus akun ${nama} (ID ${id})?\n\nPemain akan dipaksa logout dan harus membuat akun baru.`)) return;
  try {
    await setDoc(doc(db, "config", "akun_kontrol"), { dihapus: arrayUnion(p.id) }, { merge: true });
    await deleteDoc(doc(db, "players", p.id));
    await hapusLogsUntuk(p.id);
    players = players.filter((x) => x.id !== p.id);
    if (selected && selected.id === p.id) selected = null;
    renderPlayers();
    renderDetail();
    toast("Akun dihapus");
  } catch (e) {
    toast("Gagal hapus: " + (e.message || e));
  }
}

async function hapusSemuaLogs() {
  for (let i = 0; i < 50; i++) {
    const snap = await getDocs(query(collection(db, "logs"), limit(400)));
    if (snap.empty) break;
    await Promise.all(snap.docs.map((d) => deleteDoc(d.ref)));
    if (snap.size < 400) break;
  }
}

async function hapusSemuaAkun() {
  if (!isAdmin) return;
  const ketik = prompt('Ketik HAPUS untuk menghapus SEMUA akun, log, dan reset ID ke 01.\n\nTindakan ini tidak bisa dibatalkan.');
  if (ketik !== "HAPUS") {
    toast("Dibatalkan");
    return;
  }
  const btn = $("btnHapusSemua");
  btn.disabled = true;
  let total = 0;
  try {
    const kontrolRef = doc(db, "config", "akun_kontrol");
    const kontrolSnap = await getDoc(kontrolRef);
    const epochBaru = (kontrolSnap.exists() ? Number(kontrolSnap.data().epoch || 0) : 0) + 1;
    await setDoc(kontrolRef, { epoch: epochBaru, dihapus: [] }, { merge: true });

    for (let i = 0; i < 100; i++) {
      const snap = await getDocs(query(collection(db, "players"), limit(400)));
      if (snap.empty) break;
      await Promise.all(snap.docs.map((d) => deleteDoc(d.ref)));
      total += snap.size;
      if (snap.size < 400) break;
    }

    await setDoc(doc(db, "config", "id_pemain"), { nilai: 0 }, { merge: true });
    try {
      await hapusSemuaLogs();
    } catch (_) {
    }

    players = [];
    selected = null;
    renderPlayers();
    renderDetail();
    toast(`Semua akun dihapus (${total}). ID direset, akun berikutnya 01.`);
  } catch (e) {
    toast("Gagal hapus semua: " + (e.message || e));
  } finally {
    btn.disabled = false;
  }
}

async function loadGlobal() {
  try {
    const snap = await getDoc(doc(db, "config", "pengaturan"));
    globalCfg = snap.exists() ? snap.data() : {};
  } catch (_) {
    globalCfg = {};
  }
  renderGlobal();
}

function renderGlobal() {
  const cfg = globalCfg || {};
  $("g_rilis").value = cfg.rilis || "";
  const up = cfg.update || {};
  $("g_up_aktif").checked = !!up.aktif;
  $("g_up_mulai").value = up.mulai || "";
  $("g_up_mb").value = Number(up.mb ?? 100);
  const pb = cfg.perbaikan || {};
  $("g_pb_aktif").checked = !!pb.aktif;
  $("g_pb_ket").value = pb.ket || "";
  $("g_pb_selesai").value = pb.selesai || "";
  const bawaan = globalDefaults();
  $("g_unlocks").innerHTML = UNLOCKS.map((k) => `
    <label><input type="checkbox" data-gunlock="${k}" ${bawaan[k] ? "checked" : ""}> ${k}</label>
  `).join("");
}

async function simpanGlobal() {
  if (!isAdmin) return;
  const bawaan = {};
  document.querySelectorAll("[data-gunlock]").forEach((cb) => {
    bawaan[cb.dataset.gunlock] = cb.checked;
  });
  const data = {
    rilis: $("g_rilis").value.trim(),
    perbaikan: {
      aktif: $("g_pb_aktif").checked,
      ket: $("g_pb_ket").value.trim(),
      selesai: $("g_pb_selesai").value.trim(),
    },
    update: {
      aktif: $("g_up_aktif").checked,
      mulai: $("g_up_mulai").value.trim(),
      mb: Number($("g_up_mb").value) || 0,
    },
    unlocks_bawaan: bawaan,
  };
  try {
    await setDoc(doc(db, "config", "pengaturan"), data, { merge: true });
    await logAction("global", "config/pengaturan", data);
    globalCfg = { ...globalCfg, ...data };
    toast("Pengaturan global tersimpan");
    renderDetail();
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  }
}

async function bulkUnlock(buka) {
  if (!isAdmin) return;
  const tanya = buka ? "Buka semua fitur untuk semua pemain?" : "Kunci semua fitur untuk semua pemain?";
  if (!confirm(tanya)) return;
  try {
    const snap = await getDocs(query(collection(db, "players"), limit(500)));
    const u = {};
    UNLOCKS.forEach((k) => { u[k] = buka; });
    for (const p of snap.docs) {
      await updateDoc(p.ref, { unlocks: u, admin_rev: increment(1), updated_at: Date.now() });
    }
    await logAction("bulk_unlock", "players/*", { buka, jumlah: snap.size });
    await loadPlayers();
    toast(`Selesai (${snap.size} pemain).`);
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  }
}

async function showApp(user) {
  $("login").hidden = true;
  $("app").hidden = false;
  $("userbar").hidden = false;
  $("who").textContent = user.email || user.uid;
  await loadGlobal();
  loadPlayers().catch((e) => toast("Gagal memuat: " + e.message));
}

$("btnLogin").addEventListener("click", async () => {
  setMsg("");
  const email = $("email").value.trim();
  const pass = $("password").value;
  if (!email || !pass) { setMsg("Isi email dan password."); return; }
  try {
    await signInWithEmailAndPassword(auth, email, pass);
  } catch (e) {
    setMsg("Login gagal: " + (e.message || e));
  }
});

$("logout").addEventListener("click", () => signOut(auth));

$("btnPass").addEventListener("click", async () => {
  const baru = prompt("Password baru (minimal 6 karakter):");
  if (!baru) return;
  if (baru.length < 6) { toast("Minimal 6 karakter"); return; }
  try {
    await updatePassword(auth.currentUser, baru);
    toast("Password berhasil diganti");
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  }
});

$("btnReload").addEventListener("click", () => loadPlayers().catch((e) => toast(e.message)));
$("search").addEventListener("input", renderPlayers);

async function migrasiId() {
  if (!isAdmin || !auth.currentUser) return;
  const btn = $("btnMigrasiId");
  btn.disabled = true;
  try {
    const snap = await getDocs(query(collection(db, "players"), limit(500)));
    const list = snap.docs.map((d) => ({ id: d.id, data: d.data() }));
    list.sort((a, b) => {
      const ta = Number(a.data.updated_at || 0);
      const tb = Number(b.data.updated_at || 0);
      if (ta !== tb) return ta - tb;
      return String(a.data.nama || "").localeCompare(String(b.data.nama || ""));
    });
    const dipakai = new Set();
    let maks = 0;
    for (const p of list) {
      const n = Number(p.data.id_pemain || 0);
      if (n > 0) {
        dipakai.add(n);
        maks = Math.max(maks, n);
      }
    }
    const c = await getDoc(doc(db, "config", "id_pemain"));
    if (c.exists()) maks = Math.max(maks, Number(c.data().nilai || 0));

    let n = maks;
    const berikut = () => {
      do { n += 1; } while (dipakai.has(n));
      dipakai.add(n);
      return n;
    };

    const adminId = auth.currentUser.uid;
    const adminP = list.find((p) => p.id === adminId);
    if (adminP && Number(adminP.data.id_pemain || 0) <= 0) {
      let idAdmin = 1;
      if (dipakai.has(1)) idAdmin = berikut();
      else dipakai.add(1);
      await updateDoc(doc(db, "players", adminP.id), { id_pemain: idAdmin });
      adminP.data.id_pemain = idAdmin;
      maks = Math.max(maks, idAdmin);
    }

    let jumlah = 0;
    for (const p of list) {
      if (Number(p.data.id_pemain || 0) > 0) continue;
      if (adminP && p.id === adminP.id) continue;
      const id = berikut();
      await updateDoc(doc(db, "players", p.id), { id_pemain: id });
      p.data.id_pemain = id;
      jumlah += 1;
    }

    await setDoc(doc(db, "config", "id_pemain"), { nilai: Math.max(maks, n) }, { merge: true });
    toast(`ID diterapkan (${jumlah} pemain).`);
    await loadPlayers();
  } catch (e) {
    toast("Gagal: " + (e.message || e));
  } finally {
    btn.disabled = false;
  }
}

$("btnMigrasiId").addEventListener("click", migrasiId);
$("btnResetV").addEventListener("click", resetSemuaV);
$("btnHapusSemua").addEventListener("click", hapusSemuaAkun);
$("btnGlobalSave").addEventListener("click", simpanGlobal);
$("btnSemuaBuka").addEventListener("click", () => bulkUnlock(true));
$("btnSemuaKunci").addEventListener("click", () => bulkUnlock(false));

onAuthStateChanged(auth, async (user) => {
  if (!user) {
    isAdmin = false;
    $("login").hidden = false;
    $("app").hidden = true;
    $("userbar").hidden = true;
    return;
  }
  try {
    isAdmin = await isAdminUser(user);
  } catch (e) {
    setMsg("Gagal cek admin: " + (e.message || e));
    return;
  }
  if (!isAdmin) {
    setMsg("Akun ini bukan admin. Tambahkan dokumen admins/" + user.uid + " (role: admin) di Firestore.");
    await signOut(auth);
    return;
  }
  showApp(user);
});
