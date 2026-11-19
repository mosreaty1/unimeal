import { initializeApp } from "https://www.gstatic.com/firebasejs/13.4.0/firebase-app.js";
import {
  getAuth, onAuthStateChanged, signInWithEmailAndPassword, signOut,
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-auth.js";
import {
  getFirestore, collection, onSnapshot, doc, setDoc, addDoc, updateDoc, deleteDoc, writeBatch,
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-firestore.js";
import { firebaseConfig, adminEmails } from "./config.js";

const fb = initializeApp(firebaseConfig);
const auth = getAuth(fb);
const db = getFirestore(fb);

/* ------------------------------------------------------------------ i18n */
const T = {
  en: {
    appName: "Unimeal Admin", signIn: "Sign in", signOut: "Sign out", email: "Email", password: "Password",
    loginSub: "Manage universities, cafeterias, menus and orders.",
    notAdmin: "This account is not an admin.", loginFail: "Wrong email or password.",
    cafeLogo: "Cafeteria logo", zone: "Campus zone", zoneHint: "Search a place or click the map to set the campus center. Students can only order inside the circle.", searchPlace: "Search a place…", search_: "Search", useMyLocation: "My location", notFound: "Place not found", mapFail: "The map could not load", branding: "Branding", logo: "App logo", logoText: "Your logo appears in this dashboard and on the app welcome screen. A square PNG with a transparent background works best.", logoSaved: "Logo updated", splash: "Splash screen", splashText: "This image appears on the welcome screen when students open the app. Wide or square photos work best; it is resized automatically.", splashSaved: "Splash image updated", noImage: "No image set — the app shows the default cups illustration.", chooseImage: "Choose image", dashboard: "Dashboard", orders: "Orders", universities: "Universities", cafeterias: "Cafeterias",
    items: "Menu items", users: "Users", settings: "Settings",
    totalOrders: "Total orders", activeOrders: "Active orders", revenue: "Revenue", totalUsers: "Students",
    cafeteriasCount: "Cafeterias", itemsCount: "Menu items", last7: "Orders – last 7 days",
    byStatus: "Orders by status", byCafe: "Top cafeterias", recent: "Recent orders",
    add: "Add", edit: "Edit", delete: "Delete", save: "Save", cancel: "Cancel", close: "Close",
    search: "Search…", all: "All", actions: "Actions", status: "Status", total: "Total", pickup: "Pickup",
    code: "Code", student: "Student", cafeteria: "Cafeteria", university: "University", created: "Created",
    name: "Name (English)", nameAr: "Name (Arabic)", city: "City (English)", cityAr: "City (Arabic)",
    domain: "Email domain", lat: "Latitude", lng: "Longitude", radius: "Campus radius (m)", active: "Active",
    building: "Location (English)", buildingAr: "Location (Arabic)", opens: "Opens (HH:MM)", closes: "Closes (HH:MM)",
    rating: "Rating", color: "Color", desc: "Description (English)", descAr: "Description (Arabic)",
    category: "Category", kind: "Type", drink: "Drink (cup)", food: "Food", emoji: "Emoji (food)", price: "Price (EGP)",
    kcal: "Calories", hours: "Hours", image: "Product photo", upload: "Upload photo", removeImg: "Remove photo", imgHint: "Square photos look best. Images are resized automatically.", imgBad: "Please choose an image file", available: "Available", phone: "Phone", id: "ID",
    placed: "Placed", preparing: "Preparing", ready: "Ready", picked_up: "Picked up",
    Coffee: "Coffee", Cold: "Cold", Tea: "Tea", Bites: "Bites", Sweet: "Sweet",
    confirmDelete: "Delete this record permanently?", saved: "Saved", deleted: "Deleted", failed: "Something went wrong",
    noData: "Nothing here yet.", exportCsv: "Export CSV", orderDetails: "Order details",
    seedTitle: "Load demo data", seedText: "Adds 4 universities, 9 cafeterias and their menus (Arabic + English). Existing records with the same IDs are overwritten.",
    seedBtn: "Load demo data", seeded: "Demo data loaded", language: "Language", dataRules: "Security",
    rulesText: "Publish firestore.rules from the repository so only admin emails can edit the catalog. Set the same emails in admin/config.js.",
    openNow: "Open", closed: "Closed", payment: "Payment", items_: "Items",
    deleteOldOrders: "Delete finished orders", deleteOldText: "Removes every order that is already picked up.",
    deleteOldConfirm: "Delete all picked-up orders?",
  },
  ar: {
    appName: "لوحة تحكم يوني ميل", signIn: "تسجيل الدخول", signOut: "تسجيل الخروج", email: "البريد الإلكتروني", password: "كلمة المرور",
    loginSub: "أدر الجامعات والكافيتريات والقوائم والطلبات.",
    notAdmin: "هذا الحساب ليس مشرفاً.", loginFail: "البريد أو كلمة المرور غير صحيحة.",
    cafeLogo: "شعار الكافيتريا", zone: "نطاق الحرم الجامعي", zoneHint: "ابحث عن مكان أو اضغط على الخريطة لتحديد مركز الجامعة. يمكن للطلاب الطلب داخل الدائرة فقط.", searchPlace: "ابحث عن مكان…", search_: "بحث", useMyLocation: "موقعي", notFound: "لم يتم العثور على المكان", mapFail: "تعذّر تحميل الخريطة", branding: "الهوية", logo: "شعار التطبيق", logoText: "يظهر الشعار في لوحة التحكم وفي شاشة الترحيب بالتطبيق. يفضّل ملف PNG مربع بخلفية شفافة.", logoSaved: "تم تحديث الشعار", splash: "شاشة البداية", splashText: "تظهر هذه الصورة في شاشة الترحيب عند فتح الطلاب للتطبيق. الصور العريضة أو المربعة تظهر أفضل، ويتم تصغيرها تلقائياً.", splashSaved: "تم تحديث صورة شاشة البداية", noImage: "لا توجد صورة — يعرض التطبيق رسم الأكواب الافتراضي.", chooseImage: "اختيار صورة", dashboard: "الرئيسية", orders: "الطلبات", universities: "الجامعات", cafeterias: "الكافيتريات",
    items: "الأصناف", users: "المستخدمون", settings: "الإعدادات",
    totalOrders: "إجمالي الطلبات", activeOrders: "طلبات جارية", revenue: "الإيرادات", totalUsers: "الطلاب",
    cafeteriasCount: "الكافيتريات", itemsCount: "الأصناف", last7: "الطلبات – آخر 7 أيام",
    byStatus: "الطلبات حسب الحالة", byCafe: "أكثر الكافيتريات طلباً", recent: "أحدث الطلبات",
    add: "إضافة", edit: "تعديل", delete: "حذف", save: "حفظ", cancel: "إلغاء", close: "إغلاق",
    search: "بحث…", all: "الكل", actions: "إجراءات", status: "الحالة", total: "الإجمالي", pickup: "الاستلام",
    code: "الرمز", student: "الطالب", cafeteria: "الكافيتريا", university: "الجامعة", created: "التاريخ",
    name: "الاسم (إنجليزي)", nameAr: "الاسم (عربي)", city: "المدينة (إنجليزي)", cityAr: "المدينة (عربي)",
    domain: "نطاق البريد", lat: "خط العرض", lng: "خط الطول", radius: "نطاق الحرم الجامعي (م)", active: "مفعّل",
    building: "الموقع (إنجليزي)", buildingAr: "الموقع (عربي)", opens: "يفتح (س:د)", closes: "يغلق (س:د)",
    rating: "التقييم", color: "اللون", desc: "الوصف (إنجليزي)", descAr: "الوصف (عربي)",
    category: "التصنيف", kind: "النوع", drink: "مشروب (كوب)", food: "أكل", emoji: "إيموجي (للأكل)", price: "السعر (ج.م)",
    kcal: "السعرات", hours: "ساعات العمل", image: "صورة المنتج", upload: "رفع صورة", removeImg: "حذف الصورة", imgHint: "الصور المربعة تظهر أفضل. يتم تصغير الصورة تلقائياً.", imgBad: "من فضلك اختر ملف صورة", available: "متاح", phone: "الهاتف", id: "المعرّف",
    placed: "تم الطلب", preparing: "قيد التحضير", ready: "جاهز", picked_up: "تم الاستلام",
    Coffee: "قهوة", Cold: "بارد", Tea: "شاي", Bites: "وجبات خفيفة", Sweet: "حلويات",
    confirmDelete: "حذف هذا السجل نهائياً؟", saved: "تم الحفظ", deleted: "تم الحذف", failed: "حدث خطأ ما",
    noData: "لا توجد بيانات بعد.", exportCsv: "تصدير CSV", orderDetails: "تفاصيل الطلب",
    seedTitle: "تحميل بيانات تجريبية", seedText: "يضيف 4 جامعات و9 كافيتريات وقوائمها (عربي + إنجليزي). السجلات ذات المعرّف نفسه تُستبدل.",
    seedBtn: "تحميل البيانات التجريبية", seeded: "تم تحميل البيانات التجريبية", language: "اللغة", dataRules: "الأمان",
    rulesText: "انشر ملف firestore.rules من المستودع ليتمكن مشرفو البريد المحدد فقط من تعديل الكتالوج. ضع البريد نفسه في admin/config.js.",
    openNow: "مفتوح", closed: "مغلق", payment: "الدفع", items_: "الأصناف",
    deleteOldOrders: "حذف الطلبات المنتهية", deleteOldText: "يحذف كل الطلبات التي تم استلامها.",
    deleteOldConfirm: "حذف كل الطلبات المستلمة؟",
  },
};
let lang = localStorage.getItem("lang") || "ar";
const t = (k) => T[lang][k] ?? T.en[k] ?? k;
const dirAttr = () => { document.documentElement.lang = lang; document.documentElement.dir = lang === "ar" ? "rtl" : "ltr"; };

/* --------------------------------------------------------------- helpers */
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const $ = (s, r = document) => r.querySelector(s);
const money = (v) => { v = Number(v || 0); const s = Number.isInteger(v) ? String(v) : v.toFixed(2); return lang === "ar" ? `${s} ج.م` : `EGP ${s}`; };
const nm = (o) => (lang === "ar" && o?.nameAr) || o?.name || "";
const hm = (m) => `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`;
const parseHM = (s) => { const [h, m] = String(s).split(":").map(Number); return (h || 0) * 60 + (m || 0); };
const hex = (n) => "#" + (Number(n) & 0xffffff).toString(16).padStart(6, "0");
const fromHex = (h) => 0xff000000 + parseInt(h.slice(1), 16);
const fmtDate = (ms) => new Date(ms).toLocaleString(lang === "ar" ? "ar-EG" : "en-GB", { dateStyle: "medium", timeStyle: "short" });
const STATUSES = ["placed", "preparing", "ready", "picked_up"];
const CATS = ["Coffee", "Cold", "Tea", "Bites", "Sweet"];

function toast(msg, err) {
  const d = document.createElement("div");
  d.className = "toast" + (err ? " err" : "");
  d.textContent = msg;
  $("#toasts").append(d);
  setTimeout(() => d.remove(), 3200);
}
async function run(fn) {
  try { await fn(); } catch (e) { console.error(e); toast(`${t("failed")}: ${e.code || e.message}`, true); return false; }
  return true;
}

const brandDot = () => {
  const logo = (data.settings.find((x) => x.id === "splash") || {}).logo || localStorage.getItem("logo") || "";
  return logo ? `<img src="${esc(logo)}" alt="" style="width:38px;height:38px;border-radius:12px;object-fit:contain;background:#fff">` : '<span class="dot">U</span>';
};

const icons = {
  dashboard: '<path d="M3 13h8V3H3zm0 8h8v-6H3zm10 0h8V11h-8zm0-18v6h8V3z"/>',
  orders: '<path d="M7 4h10l1 4H6zM5 9h14l-1.5 11h-11z"/>',
  universities: '<path d="M12 3 1 9l11 6 9-4.9V17h2V9zM5 13.2v4L12 21l7-3.8v-4L12 17z"/>',
  cafeterias: '<path d="M4 10h13v5a4 4 0 0 1-4 4H8a4 4 0 0 1-4-4zm13 1h2a2 2 0 0 1 0 4h-2zM6 3h2v4H6zm4 0h2v4h-2z"/>',
  items: '<path d="M5 3h14l-1 4a6 6 0 0 1-4 5.6V19h3v2H7v-2h3v-6.4A6 6 0 0 1 6 7z"/>',
  users: '<path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zm0 2c-3.3 0-8 1.7-8 5v2h16v-2c0-3.3-4.7-5-8-5z"/>',
  branding: '<path d="M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zm1 13h14l-4.5-6-3.5 4.5-2.5-3z"/>',
  settings: '<path d="M19.4 13a7.6 7.6 0 0 0 0-2l2.1-1.6-2-3.5-2.5 1a7.7 7.7 0 0 0-1.7-1L15 3h-4l-.4 2.9a7.7 7.7 0 0 0-1.7 1l-2.5-1-2 3.5L6.6 11a7.6 7.6 0 0 0 0 2l-2.1 1.6 2 3.5 2.5-1a7.7 7.7 0 0 0 1.7 1L11 21h4l.4-2.9a7.7 7.7 0 0 0 1.7-1l2.5 1 2-3.5zM13 15.5a3.5 3.5 0 1 1 0-7 3.5 3.5 0 0 1 0 7z"/>',
};
const ico = (k) => `<svg viewBox="0 0 24 24" fill="currentColor">${icons[k]}</svg>`;

/* ----------------------------------------------------------------- data */
const data = { universities: [], cafeterias: [], items: [], orders: [], users: [], settings: [] };
const unsubs = [];
function listen() {
  unsubs.forEach((u) => u()); unsubs.length = 0;
  for (const c of ["universities", "cafeterias", "items", "orders", "users", "settings"]) {
    unsubs.push(onSnapshot(collection(db, c),
      (s) => { data[c] = s.docs.map((d) => ({ id: d.id, ...d.data() })); if (c === "settings") { try { localStorage.setItem("logo", (data.settings.find((x) => x.id === "splash") || {}).logo || ""); } catch {} } render(); },
      (e) => { console.error(c, e); toast(`${c}: ${e.code}`, true); }));
  }
}
const uniOf = (id) => data.universities.find((u) => u.id === id);
const cafeOf = (id) => data.cafeterias.find((c) => c.id === id);

/* ---------------------------------------------------------------- state */
let view = "dashboard";
let user = null;
let filters = { q: "", status: "", uni: "", cafe: "" };
const root = $("#app");

/* ----------------------------------------------------------------- auth */
onAuthStateChanged(auth, (u) => {
  if (u && adminEmails.length && !adminEmails.includes((u.email || "").toLowerCase())) {
    signOut(auth); user = null; renderLogin(t("notAdmin")); return;
  }
  user = u;
  if (u) { listen(); render(); } else { unsubs.forEach((x) => x()); renderLogin(); }
});

function renderLogin(err = "") {
  dirAttr();
  root.innerHTML = `
  <div class="login"><form class="box" id="lf">
    <div class="brand">${brandDot()}${esc(t("appName"))}</div>
    <p>${esc(t("loginSub"))}</p>
    <div class="field"><label>${t("email")}</label><input name="e" type="email" required autocomplete="username"></div>
    <div class="field"><label>${t("password")}</label><input name="p" type="password" required autocomplete="current-password"></div>
    <div style="color:var(--bad);min-height:22px;margin-bottom:8px" id="lerr">${esc(err)}</div>
    <div style="display:flex;gap:10px;justify-content:space-between">
      <button class="btn" type="submit">${t("signIn")}</button>
      <button class="btn light" type="button" id="ll">${lang === "ar" ? "English" : "العربية"}</button>
    </div>
  </form></div>`;
  $("#ll").onclick = () => { lang = lang === "ar" ? "en" : "ar"; localStorage.setItem("lang", lang); renderLogin(); };
  $("#lf").onsubmit = async (e) => {
    e.preventDefault();
    const f = new FormData(e.target);
    try { await signInWithEmailAndPassword(auth, f.get("e"), f.get("p")); }
    catch { $("#lerr").textContent = t("loginFail"); }
  };
}

/* ---------------------------------------------------------------- shell */
const NAV = ["dashboard", "orders", "universities", "cafeterias", "items", "users", "branding", "settings"];
function render() {
  if (!user) return;
  dirAttr();
  const focus = document.activeElement?.dataset?.keep;
  const sel = focus ? [document.activeElement.selectionStart, document.activeElement.selectionEnd] : null;
  root.innerHTML = `
  <div class="shell">
    <aside id="side">
      <div class="brand">${brandDot()}Unimeal</div>
      <nav>${NAV.map((n) => `<a data-v="${n}" class="${n === view ? "on" : ""}">${ico(n)}${t(n)}</a>`).join("")}</nav>
      <div class="grow"></div>
      <button class="btn light sm" id="lang">${lang === "ar" ? "English" : "العربية"}</button>
      <button class="btn light sm" id="out">${t("signOut")}</button>
    </aside>
    <main>
      <div class="topbar">
        <button class="icon-btn menu-btn" id="mb">☰</button>
        <h1>${t(view)}</h1>
        <span class="pill">${esc(user.email || "")}</span>
      </div>
      <div id="content">${views[view]()}</div>
    </main>
  </div>`;
  root.querySelectorAll("nav a").forEach((a) => (a.onclick = () => { view = a.dataset.v; filters = { q: "", status: "", uni: "", cafe: "" }; render(); }));
  $("#lang").onclick = () => { lang = lang === "ar" ? "en" : "ar"; localStorage.setItem("lang", lang); render(); };
  $("#out").onclick = () => signOut(auth);
  $("#mb").onclick = () => $("#side").classList.toggle("open");
  bind();
  if (focus) { const el = root.querySelector(`[data-keep="${focus}"]`); if (el) { el.focus(); try { el.setSelectionRange(...sel); } catch {} } }
}

/* ---------------------------------------------------------------- views */
function kpi(label, value, icon) {
  return `<div class="card kpi"><div class="ic">${ico(icon)}</div><div class="l">${label}</div><div class="v">${value}</div></div>`;
}
function statusPill(s) { return `<span class="pill ${s}">${t(s)}</span>`; }

const views = {
  dashboard() {
    const o = data.orders;
    const active = o.filter((x) => x.status !== "picked_up").length;
    const revenue = o.reduce((a, x) => a + (x.total || 0), 0);
    const days = [...Array(7)].map((_, i) => { const d = new Date(); d.setHours(0, 0, 0, 0); d.setDate(d.getDate() - (6 - i)); return d; });
    const per = days.map((d) => o.filter((x) => { const c = new Date(x.createdAt); c.setHours(0, 0, 0, 0); return +c === +d; }).length);
    const mx = Math.max(1, ...per);
    const byS = STATUSES.map((s) => [s, o.filter((x) => x.status === s).length]);
    const byC = {};
    o.forEach((x) => { byC[x.cafeteriaId] = (byC[x.cafeteriaId] || 0) + 1; });
    const top = Object.entries(byC).sort((a, b) => b[1] - a[1]).slice(0, 5);
    const topMax = Math.max(1, ...top.map((x) => x[1]));
    const recent = [...o].sort((a, b) => b.createdAt - a.createdAt).slice(0, 6);
    return `
    <div class="cards">
      ${kpi(t("totalOrders"), o.length, "orders")}
      ${kpi(t("activeOrders"), active, "orders")}
      ${kpi(t("revenue"), money(revenue), "dashboard")}
      ${kpi(t("totalUsers"), data.users.length, "users")}
      ${kpi(t("cafeteriasCount"), data.cafeterias.length, "cafeterias")}
      ${kpi(t("itemsCount"), data.items.length, "items")}
    </div>
    <div class="two">
      <div class="card"><h3>${t("last7")}</h3>
        <div class="bars">${per.map((n, i) => `<div class="b">${n}<i style="height:${(n / mx) * 100}%"></i>${days[i].getDate()}</div>`).join("")}</div>
      </div>
      <div class="card"><h3>${t("byStatus")}</h3>
        ${byS.map(([s, n]) => `<div class="hbar"><span>${t(s)}</span><div class="t"><i style="width:${(n / Math.max(1, o.length)) * 100}%"></i></div><b>${n}</b></div>`).join("")}
        <h3 style="margin-top:22px">${t("byCafe")}</h3>
        ${top.length ? top.map(([id, n]) => `<div class="hbar"><span>${esc(nm(cafeOf(id)) || id)}</span><div class="t"><i style="width:${(n / topMax) * 100}%"></i></div><b>${n}</b></div>`).join("") : `<div class="empty">${t("noData")}</div>`}
      </div>
    </div>
    <div class="card" style="margin-top:14px"><h3 style="margin-bottom:10px">${t("recent")}</h3>
      ${recent.length ? `<div class="tbl-wrap" style="border:0"><table><tbody>${recent.map((x) => `<tr><td><b>#${esc(x.code)}</b></td><td>${esc(x.userName)}</td><td>${esc(nm(cafeOf(x.cafeteriaId)) || x.cafeteriaName)}</td><td>${money(x.total)}</td><td>${statusPill(x.status)}</td></tr>`).join("")}</tbody></table></div>` : `<div class="empty">${t("noData")}</div>`}
    </div>`;
  },

  orders() {
    let rows = [...data.orders].sort((a, b) => b.createdAt - a.createdAt);
    const q = filters.q.toLowerCase();
    rows = rows.filter((x) =>
      (!filters.status || x.status === filters.status) &&
      (!filters.uni || x.universityId === filters.uni) &&
      (!filters.cafe || x.cafeteriaId === filters.cafe) &&
      (!q || `${x.code} ${x.userName}`.toLowerCase().includes(q)));
    return `
    <div class="tools">
      <input data-keep="q" data-f="q" placeholder="${t("search")}" value="${esc(filters.q)}">
      <select data-f="status"><option value="">${t("status")}: ${t("all")}</option>${STATUSES.map((s) => `<option value="${s}" ${filters.status === s ? "selected" : ""}>${t(s)}</option>`).join("")}</select>
      <select data-f="uni"><option value="">${t("university")}: ${t("all")}</option>${data.universities.map((u) => `<option value="${esc(u.id)}" ${filters.uni === u.id ? "selected" : ""}>${esc(nm(u))}</option>`).join("")}</select>
      <select data-f="cafe"><option value="">${t("cafeteria")}: ${t("all")}</option>${data.cafeterias.filter((c) => !filters.uni || c.universityId === filters.uni).map((c) => `<option value="${esc(c.id)}" ${filters.cafe === c.id ? "selected" : ""}>${esc(nm(c))}</option>`).join("")}</select>
      <button class="btn light" id="csv">${t("exportCsv")}</button>
    </div>
    <div class="tbl-wrap"><table>
      <thead><tr><th>${t("code")}</th><th>${t("student")}</th><th>${t("cafeteria")}</th><th>${t("total")}</th><th>${t("pickup")}</th><th>${t("status")}</th><th></th></tr></thead>
      <tbody>${rows.map((x) => `<tr>
        <td><b>#${esc(x.code)}</b><div style="font-size:12px;color:var(--muted)">${fmtDate(x.createdAt)}</div></td>
        <td>${esc(x.userName)}</td>
        <td>${esc(nm(cafeOf(x.cafeteriaId)) || x.cafeteriaName)}</td>
        <td>${money(x.total)}</td>
        <td>${fmtDate(x.pickupAt)}</td>
        <td><select data-order="${esc(x.id)}" style="width:auto;padding:7px 10px">${STATUSES.map((s) => `<option value="${s}" ${x.status === s ? "selected" : ""}>${t(s)}</option>`).join("")}</select></td>
        <td><div class="actions"><button class="btn light sm" data-view="${esc(x.id)}">${t("orderDetails")}</button><button class="btn bad sm" data-del="orders:${esc(x.id)}">${t("delete")}</button></div></td>
      </tr>`).join("")}</tbody></table>${rows.length ? "" : `<div class="empty">${t("noData")}</div>`}</div>`;
  },

  universities: () => crudTable("universities", [
    ["name", (r) => `<b>${esc(nm(r))}</b><div style="font-size:12px;color:var(--muted)">${esc(lang === "ar" ? r.cityAr || r.city : r.city)}</div>`, "name"],
    ["domain", (r) => `@${esc(r.emailDomain)}`, "domain"],
    ["radius", (r) => `${r.radius} m`, "radius"],
    ["active", (r) => onoff(r.active !== false), "active"],
  ]),

  cafeterias: () => crudTable("cafeterias", [
    ["name", (r) => `${r.logo ? `<img class="thumb" src="${esc(r.logo)}" alt="">` : `<span class="swatch" style="background:${hex(r.color)}"></span>`} <b>${esc(nm(r))}</b>`, "name"],
    ["university", (r) => esc(nm(uniOf(r.universityId)) || r.universityId), "university"],
    ["building", (r) => esc(lang === "ar" ? r.buildingAr || r.building : r.building), "building"],
    ["opens", (r) => `${hm(r.opens)} – ${hm(r.closes)}`, "hours"],
    ["active", (r) => onoff(r.active !== false), "active"],
  ]),

  items() {
    let rows = data.items.filter((x) =>
      (!filters.cafe || x.cafeteriaId === filters.cafe) &&
      (!filters.q || `${x.name} ${x.nameAr}`.toLowerCase().includes(filters.q.toLowerCase())));
    return `
    <div class="tools">
      <input data-keep="q" data-f="q" placeholder="${t("search")}" value="${esc(filters.q)}">
      <select data-f="cafe"><option value="">${t("cafeteria")}: ${t("all")}</option>${data.cafeterias.map((c) => `<option value="${esc(c.id)}" ${filters.cafe === c.id ? "selected" : ""}>${esc(nm(c))} · ${esc(nm(uniOf(c.universityId)))}</option>`).join("")}</select>
      <button class="btn accent" data-add="items">+ ${t("add")}</button>
    </div>
    <div class="tbl-wrap"><table>
      <thead><tr><th>${t("name")}</th><th>${t("cafeteria")}</th><th>${t("category")}</th><th>${t("price")}</th><th>${t("available")}</th><th></th></tr></thead>
      <tbody>${rows.map((r) => `<tr>
        <td>${r.image ? `<img class="thumb" src="${esc(r.image)}" alt="">` : `<span class="swatch" style="background:${hex(r.color)}"></span> ${esc(r.emoji || "")}`} <b>${esc(nm(r))}</b></td>
        <td>${esc(nm(cafeOf(r.cafeteriaId)) || r.cafeteriaId)}</td>
        <td>${t(r.category)}</td><td>${money(r.price)}</td><td>${onoff(r.available !== false)}</td>
        <td><div class="actions"><button class="btn light sm" data-edit="items:${esc(r.id)}">${t("edit")}</button><button class="btn bad sm" data-del="items:${esc(r.id)}">${t("delete")}</button></div></td>
      </tr>`).join("")}</tbody></table>${rows.length ? "" : `<div class="empty">${t("noData")}</div>`}</div>`;
  },

  users() {
    const q = filters.q.toLowerCase();
    const rows = data.users.filter((u) => !q || `${u.name} ${u.email} ${u.phone}`.toLowerCase().includes(q));
    return `
    <div class="tools"><input data-keep="q" data-f="q" placeholder="${t("search")}" value="${esc(filters.q)}"></div>
    <div class="tbl-wrap"><table>
      <thead><tr><th>${t("student")}</th><th>${t("email")}</th><th>${t("phone")}</th><th>${t("university")}</th><th>${t("orders")}</th><th></th></tr></thead>
      <tbody>${rows.map((u) => `<tr><td><b>${esc(u.name)}</b></td><td>${esc(u.email)}</td><td dir="ltr">${esc(u.phone)}</td>
        <td>${esc(nm(uniOf(u.universityId)) || u.universityId)}</td>
        <td>${data.orders.filter((o) => o.userId === u.id).length}</td>
        <td><div class="actions"><button class="btn bad sm" data-del="users:${esc(u.id)}">${t("delete")}</button></div></td></tr>`).join("")}</tbody></table>
      ${rows.length ? "" : `<div class="empty">${t("noData")}</div>`}</div>`;
  },

  branding() {
    const cfg = data.settings.find((x) => x.id === "splash") || {};
    const img = cfg.image || "";
    const logo = cfg.logo || "";
    return `
    <div class="card" style="max-width:760px;margin-bottom:14px">
      <h3>${t("logo")}</h3>
      <p style="color:var(--muted);line-height:1.7">${t("logoText")}</p>
      <div class="imgbox">
        <div class="imgprev" style="background:repeating-conic-gradient(#e6ecf3 0 25%,#fff 0 50%) 0 0/16px 16px">${logo ? `<img src="${esc(logo)}" alt="" style="object-fit:contain">` : "🖼"}</div>
        <div style="flex:1;min-width:0">
          <input type="file" accept="image/*" id="logofile" style="padding:9px">
          ${logo ? `<button class="btn bad sm" id="logorm" style="margin-top:10px">${t("removeImg")}</button>` : ""}
        </div>
      </div>
    </div>
    <div class="card" style="max-width:760px"><h3 style="margin-bottom:8px">${t("splash")}</h3>
      <p style="color:var(--muted);line-height:1.7;margin-top:0">${t("splashText")}</p>
      <div class="imgbox" style="align-items:flex-start;flex-wrap:wrap">
        <div class="phone"><div class="phone-in">${img ? `<img src="${esc(img)}" alt="">` : `<span style="padding:16px;text-align:center;color:var(--muted);font-size:12px">${t("noImage")}</span>`}</div></div>
        <div style="flex:1;min-width:220px">
          <input type="file" accept="image/*" id="splashfile" style="padding:9px">
          <div style="display:flex;gap:10px;margin-top:14px;flex-wrap:wrap">
            ${img ? `<button class="btn bad" id="splashrm">${t("removeImg")}</button>` : ""}
          </div>
        </div>
      </div>
    </div>`;
  },

  settings() {
    return `
    <div class="note"><b>${t("dataRules")}.</b> ${t("rulesText")}</div>
    <div class="cards" style="grid-template-columns:repeat(auto-fit,minmax(280px,1fr))">
      <div class="card"><h3>${t("seedTitle")}</h3><p style="color:var(--muted);line-height:1.6">${t("seedText")}</p>
        <button class="btn accent" id="seed">${t("seedBtn")}</button></div>
      <div class="card"><h3>${t("deleteOldOrders")}</h3><p style="color:var(--muted);line-height:1.6">${t("deleteOldText")}</p>
        <button class="btn bad" id="purge">${t("deleteOldOrders")}</button></div>
      <div class="card"><h3>${t("language")}</h3><p style="color:var(--muted)">العربية / English</p>
        <button class="btn light" id="lang2">${lang === "ar" ? "English" : "العربية"}</button></div>
    </div>`;
  },
};

const onoff = (b) => `<span class="pill ${b ? "on" : "off"}">${b ? t("active") : "—"}</span>`;

function crudTable(coll, cols) {
  const rows = data[coll];
  return `
  <div class="tools"><span style="flex:1"></span><button class="btn accent" data-add="${coll}">+ ${t("add")}</button></div>
  <div class="tbl-wrap"><table>
    <thead><tr>${cols.map((c) => `<th>${t(c[2])}</th>`).join("")}<th></th></tr></thead>
    <tbody>${rows.map((r) => `<tr>${cols.map((c) => `<td>${c[1](r)}</td>`).join("")}
      <td><div class="actions"><button class="btn light sm" data-edit="${coll}:${esc(r.id)}">${t("edit")}</button><button class="btn bad sm" data-del="${coll}:${esc(r.id)}">${t("delete")}</button></div></td></tr>`).join("")}</tbody></table>
    ${rows.length ? "" : `<div class="empty">${t("noData")}</div>`}</div>`;
}

/* ------------------------------------------------------------ form specs */
const spec = {
  universities: {
    idField: true,
    fields: [
      ["name", "text"], ["nameAr", "text"], ["city", "text"], ["cityAr", "text"],
      ["emailDomain", "text", "domain"], ["lat", "number"], ["lng", "number"], ["radius", "number"], ["active", "check"],
    ],
    defaults: { radius: 1500, active: true, lat: 30, lng: 31 },
  },
  cafeterias: {
    fields: [
      ["universityId", "uni", "university"], ["name", "text"], ["nameAr", "text"],
      ["building", "text"], ["buildingAr", "text"], ["opens", "time"], ["closes", "time"],
      ["logo", "image", "cafeLogo"], ["rating", "number"], ["color", "color"], ["active", "check"],
    ],
    defaults: { opens: 480, closes: 1200, rating: 4.5, color: 0xffbfe6ff, active: true },
  },
  items: {
    fields: [
      ["cafeteriaId", "cafe", "cafeteria"], ["name", "text"], ["nameAr", "text"],
      ["desc", "area"], ["descAr", "area"], ["category", "cat"], ["kind", "kind"], ["emoji", "text"],
      ["image", "image"], ["price", "number"], ["kcal", "number"], ["rating", "number"], ["color", "color"], ["available", "check"],
    ],
    defaults: { category: "Coffee", kind: "cup", price: 50, kcal: 100, rating: 4.5, color: 0xff2e86de, available: true },
  },
};

function fieldHtml([key, type, label], val) {
  const l = t(label || key);
  const name = `name="${key}"`;
  let inner;
  if (type === "text") inner = `<input ${name} value="${esc(val ?? "")}" ${key === "name" ? "required" : ""}>`;
  else if (type === "number") inner = `<input ${name} type="number" step="any" value="${esc(val ?? "")}">`;
  else if (type === "area") inner = `<textarea ${name} rows="2">${esc(val ?? "")}</textarea>`;
  else if (type === "check") return `<div class="field"><label style="display:flex;gap:10px;align-items:center;font-size:14px;color:var(--ink)"><input ${name} type="checkbox" ${val !== false ? "checked" : ""}>${l}</label></div>`;
  else if (type === "image") return `<div class="field" style="grid-column:1/-1"><label>${l}</label>
    <div class="imgbox"><div class="imgprev">${val ? `<img src="${esc(val)}" alt="">` : "🖼"}</div>
    <div style="flex:1;min-width:0"><input type="hidden" name="${key}" value="${esc(val || "")}">
      <input type="file" accept="image/*" data-imgfile style="padding:9px">
      <div style="font-size:12px;color:var(--muted);margin:6px 4px">${t("imgHint")}</div>
      <button type="button" class="btn light sm" data-imgrm>${t("removeImg")}</button></div></div></div>`;
  else if (type === "color") inner = `<input ${name} type="color" value="${hex(val ?? 0xff2e86de)}">`;
  else if (type === "time") inner = `<input ${name} type="time" value="${hm(val ?? 480)}">`;
  else if (type === "uni") inner = `<select ${name}>${data.universities.map((u) => `<option value="${esc(u.id)}" ${val === u.id ? "selected" : ""}>${esc(nm(u))}</option>`).join("")}</select>`;
  else if (type === "cafe") inner = `<select ${name}>${data.cafeterias.map((c) => `<option value="${esc(c.id)}" ${val === c.id ? "selected" : ""}>${esc(nm(c))} · ${esc(nm(uniOf(c.universityId)))}</option>`).join("")}</select>`;
  else if (type === "cat") inner = `<select ${name}>${CATS.map((c) => `<option value="${c}" ${val === c ? "selected" : ""}>${t(c)}</option>`).join("")}</select>`;
  else if (type === "kind") inner = `<select ${name}><option value="cup" ${val === "cup" ? "selected" : ""}>${t("drink")}</option><option value="food" ${val === "food" ? "selected" : ""}>${t("food")}</option></select>`;
  return `<div class="field"><label>${l}</label>${inner}</div>`;
}

function compressImage(file, max = 560, quality = 0.82) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    const url = URL.createObjectURL(file);
    img.onload = () => {
      const k = Math.min(1, max / Math.max(img.width, img.height));
      const c = document.createElement("canvas");
      c.width = Math.round(img.width * k); c.height = Math.round(img.height * k);
      c.getContext("2d").drawImage(img, 0, 0, c.width, c.height);
      URL.revokeObjectURL(url);
      let out = c.toDataURL("image/webp", quality);
      if (!out.startsWith("data:image/webp")) out = c.toDataURL("image/jpeg", quality);
      resolve(out);
    };
    img.onerror = () => { URL.revokeObjectURL(url); reject(new Error("bad image")); };
    img.src = url;
  });
}

let leafletP;
function loadLeaflet() {
  if (window.L) return Promise.resolve(window.L);
  leafletP ||= new Promise((res, rej) => {
    const l = document.createElement("link");
    l.rel = "stylesheet"; l.href = "https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css";
    document.head.append(l);
    const s = document.createElement("script");
    s.src = "https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js";
    s.onload = () => res(window.L); s.onerror = rej;
    document.head.append(s);
  });
  return leafletP;
}

// Real map (OpenStreetMap) to pick the campus center and see the order radius.
async function initZoneMap(form) {
  let L;
  try { L = await loadLeaflet(); } catch { toast(t("mapFail"), true); return; }
  const el = form.querySelector("#zonemap");
  if (!el || !el.isConnected) return;
  const latI = form.elements.lat, lngI = form.elements.lng, radI = form.elements.radius;
  const lat0 = parseFloat(latI.value) || 30.0444, lng0 = parseFloat(lngI.value) || 31.2357;
  const map = L.map(el).setView([lat0, lng0], 15);
  L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", { maxZoom: 19, attribution: "&copy; OpenStreetMap" }).addTo(map);
  const marker = L.marker([lat0, lng0], { draggable: true }).addTo(map);
  const circle = L.circle([lat0, lng0], { radius: parseFloat(radI.value) || 1500, color: "#2eb5f5", fillOpacity: 0.15 }).addTo(map);
  const fit = () => map.fitBounds(circle.getBounds(), { padding: [20, 20] });
  const setPos = (la, ln, refit) => {
    latI.value = (+la).toFixed(6); lngI.value = (+ln).toFixed(6);
    marker.setLatLng([la, ln]); circle.setLatLng([la, ln]);
    if (refit) fit(); else map.panTo([la, ln]);
  };
  setTimeout(() => { map.invalidateSize(); fit(); }, 150);
  map.on("click", (e) => setPos(e.latlng.lat, e.latlng.lng));
  marker.on("dragend", () => { const p = marker.getLatLng(); setPos(p.lat, p.lng); });
  const fromInputs = () => { const la = parseFloat(latI.value), ln = parseFloat(lngI.value); if (!isNaN(la) && !isNaN(ln)) { marker.setLatLng([la, ln]); circle.setLatLng([la, ln]); } circle.setRadius(parseFloat(radI.value) || 1500); };
  [latI, lngI, radI].forEach((i) => i.addEventListener("input", fromInputs));
  radI.addEventListener("change", fit);
  form.querySelector("#mapgo").onclick = async () => {
    const q = form.querySelector("#mapq").value.trim();
    if (!q) return;
    try {
      const r = await (await fetch("https://nominatim.openstreetmap.org/search?format=json&limit=1&q=" + encodeURIComponent(q), { headers: { "Accept-Language": lang } })).json();
      if (!r.length) return toast(t("notFound"), true);
      setPos(+r[0].lat, +r[0].lon, true);
    } catch { toast(t("mapFail"), true); }
  };
  form.querySelector("#mapq").addEventListener("keydown", (e) => { if (e.key === "Enter") { e.preventDefault(); form.querySelector("#mapgo").click(); } });
  form.querySelector("#mapme").onclick = () => navigator.geolocation?.getCurrentPosition(
    (p) => setPos(p.coords.latitude, p.coords.longitude, true), () => toast(t("mapFail"), true));
}

function openForm(coll, rec) {
  const sp = spec[coll];
  const isNew = !rec;
  const val = rec || { ...sp.defaults, ...(filters.cafe && coll === "items" ? { cafeteriaId: filters.cafe } : {}) };
  const bg = document.createElement("div");
  bg.className = "modal-bg";
  bg.innerHTML = `<form class="modal"><h2>${t(isNew ? "add" : "edit")} · ${t(coll === "items" ? "items" : coll)}</h2>
    ${sp.idField && isNew ? `<div class="field"><label>${t("id")}</label><input name="__id" required pattern="[a-z0-9_-]+" placeholder="cu"></div>` : ""}
    <div class="grid2">${sp.fields.map((f) => fieldHtml(f, val[f[0]])).join("")}</div>
    ${coll === "universities" ? `<div class="field"><label>${t("zone")}</label>
      <div class="mapbar"><input id="mapq" placeholder="${t("searchPlace")}"><button type="button" class="btn light sm" id="mapgo">${t("search_")}</button><button type="button" class="btn light sm" id="mapme">${t("useMyLocation")}</button></div>
      <div id="zonemap"></div><div style="font-size:12px;color:var(--muted);margin:6px 4px">${t("zoneHint")}</div></div>` : ""}
    <div class="foot"><button type="button" class="btn light" data-x>${t("cancel")}</button><button class="btn" type="submit">${t("save")}</button></div></form>`;
  document.body.append(bg);
  bg.onclick = (e) => { if (e.target === bg || e.target.dataset.x !== undefined) bg.remove(); };
  const form = bg.querySelector("form");
  if (coll === "universities") initZoneMap(form);
  const setPrev = (v) => { const p = form.querySelector(".imgprev"); if (p) p.innerHTML = v ? `<img src="${esc(v)}" alt="">` : "🖼"; };
  form.querySelector("[data-imgfile]")?.addEventListener("change", async (e) => {
    const f = e.target.files[0];
    if (!f) return;
    if (!f.type.startsWith("image/")) { toast(t("imgBad"), true); return; }
    try { const d = await compressImage(f, coll === "cafeterias" ? 400 : 560, 0.9); form.querySelector("input[type=hidden]").value = d; setPrev(d); }
    catch { toast(t("imgBad"), true); }
  });
  form.querySelector("[data-imgrm]")?.addEventListener("click", () => { form.querySelector("input[type=hidden]").value = ""; setPrev(""); const i = form.querySelector("[data-imgfile]"); if (i) i.value = ""; });
  form.onsubmit = async (e) => {
    e.preventDefault();
    const f = new FormData(e.target);
    const out = {};
    for (const [key, type] of sp.fields) {
      if (type === "check") out[key] = f.get(key) === "on";
      else if (type === "number") out[key] = Number(f.get(key) || 0);
      else if (type === "color") out[key] = fromHex(f.get(key));
      else if (type === "time") out[key] = parseHM(f.get(key));
      else out[key] = (f.get(key) ?? "").toString().trim();
    }
    if (coll === "items") { out.kind === "cup" && (out.emoji = ""); }
    const ok = await run(async () => {
      if (isNew && sp.idField) await setDoc(doc(db, coll, f.get("__id")), out);
      else if (isNew) await addDoc(collection(db, coll), out);
      else await updateDoc(doc(db, coll, rec.id), out);
    });
    if (ok) { toast(t("saved")); bg.remove(); }
  };
}

function orderModal(o) {
  const bg = document.createElement("div");
  bg.className = "modal-bg";
  bg.innerHTML = `<div class="modal"><h2>#${esc(o.code)} · ${esc(o.userName)}</h2>
    <p style="color:var(--muted)">${esc(nm(cafeOf(o.cafeteriaId)) || o.cafeteriaName)} · ${esc(nm(uniOf(o.universityId)))}<br>${t("created")}: ${fmtDate(o.createdAt)} · ${t("pickup")}: ${fmtDate(o.pickupAt)}<br>${t("payment")}: ${esc(o.payment)}</p>
    <div class="tbl-wrap" style="margin:14px 0"><table style="min-width:0"><tbody>
      ${(o.lines || []).map((l) => `<tr><td>${l.qty} × ${esc(lang === "ar" && l.nameAr ? l.nameAr : l.name)}<div style="font-size:12px;color:var(--muted)">${esc(l.size)}</div></td><td>${money(l.price * l.qty)}</td></tr>`).join("")}
      <tr><td><b>${t("total")}</b></td><td><b>${money(o.total)}</b></td></tr></tbody></table></div>
    <div class="foot"><button class="btn" data-x>${t("close")}</button></div></div>`;
  document.body.append(bg);
  bg.onclick = (e) => { if (e.target === bg || e.target.dataset.x !== undefined) bg.remove(); };
}

/* -------------------------------------------------------------- bindings */
function bind() {
  root.querySelectorAll("[data-f]").forEach((el) => {
    el.oninput = el.onchange = () => { filters[el.dataset.f] = el.value; if (el.dataset.f === "uni") filters.cafe = ""; render(); };
  });
  root.querySelectorAll("[data-add]").forEach((b) => (b.onclick = () => openForm(b.dataset.add)));
  root.querySelectorAll("[data-edit]").forEach((b) => (b.onclick = () => {
    const [c, id] = b.dataset.edit.split(":");
    openForm(c, data[c].find((r) => r.id === id));
  }));
  root.querySelectorAll("[data-del]").forEach((b) => (b.onclick = async () => {
    if (!confirm(t("confirmDelete"))) return;
    const [c, id] = b.dataset.del.split(":");
    if (await run(() => deleteDoc(doc(db, c, id)))) toast(t("deleted"));
  }));
  root.querySelectorAll("[data-order]").forEach((s) => (s.onchange = () => run(() => updateDoc(doc(db, "orders", s.dataset.order), { status: s.value }))));
  root.querySelectorAll("[data-view]").forEach((b) => (b.onclick = () => orderModal(data.orders.find((o) => o.id === b.dataset.view))));
  $("#logofile")?.addEventListener("change", async (e) => {
    const f = e.target.files[0];
    if (!f) return;
    if (!f.type.startsWith("image/")) return toast(t("imgBad"), true);
    let d;
    try { d = await compressImage(f, 400, 0.9); } catch { return toast(t("imgBad"), true); }
    if (await run(() => setDoc(doc(db, "settings", "splash"), { logo: d, updatedAt: Date.now() }, { merge: true }))) toast(t("logoSaved"));
  });
  $("#logorm")?.addEventListener("click", async () => {
    if (await run(() => setDoc(doc(db, "settings", "splash"), { logo: "", updatedAt: Date.now() }, { merge: true }))) toast(t("logoSaved"));
  });
  $("#splashfile")?.addEventListener("change", async (e) => {
    const f = e.target.files[0];
    if (!f) return;
    if (!f.type.startsWith("image/")) return toast(t("imgBad"), true);
    let d;
    try { d = await compressImage(f, 1000, 0.8); } catch { return toast(t("imgBad"), true); }
    if (await run(() => setDoc(doc(db, "settings", "splash"), { image: d, updatedAt: Date.now() }, { merge: true }))) toast(t("splashSaved"));
  });
  $("#splashrm")?.addEventListener("click", async () => {
    if (await run(() => setDoc(doc(db, "settings", "splash"), { image: "", updatedAt: Date.now() }, { merge: true }))) toast(t("splashSaved"));
  });
  $("#csv")?.addEventListener("click", exportCsv);
  $("#seed")?.addEventListener("click", seedDemo);
  $("#lang2")?.addEventListener("click", () => { lang = lang === "ar" ? "en" : "ar"; localStorage.setItem("lang", lang); render(); });
  $("#purge")?.addEventListener("click", async () => {
    if (!confirm(t("deleteOldConfirm"))) return;
    const done = data.orders.filter((o) => o.status === "picked_up");
    for (let i = 0; i < done.length; i += 400) {
      const b = writeBatch(db);
      done.slice(i, i + 400).forEach((o) => b.delete(doc(db, "orders", o.id)));
      if (!(await run(() => b.commit()))) return;
    }
    toast(t("deleted"));
  });
}

function exportCsv() {
  const rows = [["code", "student", "university", "cafeteria", "total", "payment", "status", "pickup", "created"]];
  data.orders.forEach((o) => rows.push([o.code, o.userName, nm(uniOf(o.universityId)), nm(cafeOf(o.cafeteriaId)) || o.cafeteriaName, o.total, o.payment, o.status, new Date(o.pickupAt).toISOString(), new Date(o.createdAt).toISOString()]));
  const csv = "﻿" + rows.map((r) => r.map((c) => `"${String(c ?? "").replace(/"/g, '""')}"`).join(",")).join("\n");
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([csv], { type: "text/csv;charset=utf-8" }));
  a.download = "unimeal-orders.csv";
  a.click();
}

/* ------------------------------------------------------------- demo data */
const SEED_UNIS = [
  ["cu", "Cairo University", "جامعة القاهرة", "Giza", "الجيزة", "cu.edu.eg", 30.0262, 31.2101, 1800],
  ["asu", "Ain Shams University", "جامعة عين شمس", "Cairo", "القاهرة", "asu.edu.eg", 30.0766, 31.2808, 1500],
  ["auc", "American University in Cairo", "الجامعة الأمريكية بالقاهرة", "New Cairo", "القاهرة الجديدة", "aucegypt.edu", 30.0197, 31.5, 1500],
  ["ksu", "King Saud University", "جامعة الملك سعود", "Riyadh", "الرياض", "ksu.edu.sa", 24.7136, 46.62, 2500],
];
const SEED_CAFES = [
  ["cu-main", "cu", "Brew Nest", "عش القهوة", "Main Library, Ground Floor", "المكتبة المركزية، الدور الأرضي", 450, 1200, 4.6, 0xffbfe6ff],
  ["cu-eng", "cu", "Steamy Bean", "حبة البخار", "Engineering Faculty", "كلية الهندسة", 480, 1140, 4.4, 0xffffd6de],
  ["cu-med", "cu", "Latte Loop", "دورة اللاتيه", "Medicine Campus", "كلية الطب", 420, 1320, 4.8, 0xffdad6ff],
  ["asu-main", "asu", "Java Joy", "بهجة جافا", "Central Plaza", "الساحة المركزية", 480, 1260, 4.9, 0xffffebb0],
  ["asu-sci", "asu", "Bean Wave", "موجة البن", "Faculty of Science", "كلية العلوم", 480, 1080, 4.5, 0xffd3f5dc],
  ["auc-1", "auc", "Brew Nest", "عش القهوة", "Student Union", "اتحاد الطلاب", 480, 1380, 4.7, 0xffbfe6ff],
  ["auc-2", "auc", "Smiths Chips", "رقائق سميث", "Campus Courtyard", "ساحة الحرم", 540, 1200, 4.6, 0xffffddbb],
  ["ksu-1", "ksu", "Latte Loop", "دورة اللاتيه", "Main Mall", "المول الرئيسي", 420, 1320, 4.8, 0xffdad6ff],
  ["ksu-2", "ksu", "Steamy Bean", "حبة البخار", "College of Engineering", "كلية الهندسة", 450, 1140, 4.4, 0xffffd6de],
];
const SEED_ITEMS = [
  ["Latte", "لاتيه", "Smooth espresso with steamed foamed milk", "إسبريسو ناعم مع حليب مبخّر ورغوة", "Coffee", "cup", "", 60, 4.8, 0xff7b4fd6, 190],
  ["Cappuccino", "كابتشينو", "Double shot, velvety milk foam", "شوت مزدوج برغوة حليب مخملية", "Coffee", "cup", "", 55, 4.7, 0xff8c4a2f, 120],
  ["Mocha", "موكا", "Espresso, chocolate and steamed milk", "إسبريسو وشوكولاتة وحليب مبخّر", "Coffee", "cup", "", 65, 4.6, 0xff5b2b2b, 290],
  ["Iced Latte", "لاتيه مثلج", "Cold milk over ice with a double shot", "حليب بارد على الثلج مع شوت مزدوج", "Cold", "cup", "", 65, 4.9, 0xff2e86de, 160],
  ["Cold Brew", "كولد برو", "Steeped 18 hours, served over ice", "منقوع ١٨ ساعة ويُقدَّم على الثلج", "Cold", "cup", "", 70, 4.5, 0xff1d3557, 10],
  ["Karak Tea", "شاي كرك", "Spiced tea simmered with milk", "شاي متبّل مطبوخ مع الحليب", "Tea", "cup", "", 35, 4.8, 0xffe0952b, 140],
  ["Green Tea", "شاي أخضر", "Light, fresh and calming", "خفيف ومنعش ومهدّئ", "Tea", "cup", "", 30, 4.2, 0xff3da66b, 5],
  ["Croissant", "كرواسون", "Buttery, flaky and baked fresh daily", "زبدة وطبقات هشّة، يُخبز طازجاً يومياً", "Bites", "food", "🥐", 40, 4.7, 0xffe8a33d, 270],
  ["Chicken Sandwich", "ساندويتش دجاج", "Grilled chicken, lettuce, garlic mayo", "دجاج مشوي وخس ومايونيز بالثوم", "Bites", "food", "🥪", 85, 4.6, 0xffd97b3d, 430],
  ["Falafel Wrap", "رابط فلافل", "Crispy falafel, tahini and pickles", "فلافل مقرمشة مع طحينة ومخلل", "Bites", "food", "🌯", 50, 4.8, 0xff8bc34a, 380],
  ["Fries", "بطاطس مقلية", "Golden and crispy, lightly salted", "ذهبية ومقرمشة بملح خفيف", "Bites", "food", "🍟", 35, 4.4, 0xfff4b400, 310],
  ["Brownie", "براوني", "Fudgy chocolate brownie", "براوني شوكولاتة غنيّ", "Sweet", "food", "🍫", 45, 4.9, 0xff6d4c41, 350],
  ["Cheesecake", "تشيز كيك", "Creamy slice with berry sauce", "شريحة كريمية مع صلصة التوت", "Sweet", "food", "🍰", 60, 4.7, 0xffe57399, 410],
  ["Orange Juice", "عصير برتقال", "Freshly squeezed, no sugar added", "عصير طازج بدون سكر مضاف", "Cold", "cup", "", 40, 4.6, 0xfffb8c00, 110],
];
async function seedDemo() {
  const ops = [];
  SEED_UNIS.forEach(([id, name, nameAr, city, cityAr, emailDomain, lat, lng, radius]) =>
    ops.push([doc(db, "universities", id), { name, nameAr, city, cityAr, emailDomain, lat, lng, radius, active: true }]));
  SEED_CAFES.forEach(([id, universityId, name, nameAr, building, buildingAr, opens, closes, rating, color]) => {
    ops.push([doc(db, "cafeterias", id), { universityId, name, nameAr, building, buildingAr, opens, closes, rating, color, active: true }]);
    SEED_ITEMS.forEach((it, i) => {
      const [n, nAr, d, dAr, category, kind, emoji, price, r, color, kcal] = it;
      ops.push([doc(db, "items", `${id}-${i}`), { cafeteriaId: id, name: n, nameAr: nAr, desc: d, descAr: dAr, category, kind, emoji, price, rating: r, color, kcal, available: true }]);
    });
  });
  const ok = await run(async () => {
    for (let i = 0; i < ops.length; i += 400) {
      const b = writeBatch(db);
      ops.slice(i, i + 400).forEach(([ref, v]) => b.set(ref, v));
      await b.commit();
    }
  });
  if (ok) toast(t("seeded"));
}
