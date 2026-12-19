window.EBUY_NOTIFY = (() => {
  const THRESHOLD = 40;
  const OPTIN_KEY = "ebuy_heavy_deal_optin";

  function calcDiscount(p) {
    const mrp = Number(p?.mrp || 0);
    const price = Number(p?.price || 0);
    if (typeof p?.discount_percent === "number") return p.discount_percent;
    return mrp > price && mrp > 0 ? Math.round(((mrp - price) / mrp) * 100) : 0;
  }

  function getHeavyDiscountItems(products) {
    return (Array.isArray(products) ? products : []).filter((p) => calcDiscount(p) >= THRESHOLD);
  }

  function showInAppDiscountBanner(items) {
    if (!items.length || document.getElementById("ebuy-deal-toast")) return;
    const top = items[0];
    const disc = calcDiscount(top);

    const toast = document.createElement("div");
    toast.id = "ebuy-deal-toast";
    toast.style.cssText =
      "position:fixed;bottom:76px;left:12px;right:12px;z-index:60;background:#0f172a;color:#fff;padding:12px 14px;border-radius:16px;display:flex;align-items:center;justify-content:space-between;gap:10px;box-shadow:0 10px 25px rgba(0,0,0,.25);font-size:12px;";
    toast.innerHTML =
      `<div><b>Heavy Discount Alert!</b> Up to ${disc}% off on ${String(top.name || "select items")}</div>` +
      `<button type="button" style="background:#ffe500;color:#0f172a;font-weight:800;padding:6px 10px;border-radius:10px;border:0;">OK</button>`;
    toast.querySelector("button").onclick = () => toast.remove();
    document.body.appendChild(toast);
  }

  async function subscribeHeavyDeals(sb, products, email = "", phone = "") {
    const deals = getHeavyDiscountItems(products).slice(0, 10);
    try {
      localStorage.setItem(OPTIN_KEY, JSON.stringify({ email, phone, ts: Date.now() }));
    } catch (_) {}

    if (sb) {
      const { error } = await sb.from("discount_alerts").insert([{
        customer_email: email || null,
        customer_phone: phone || null,
        min_discount: THRESHOLD,
        product_snapshot: deals.map((d) => ({
          id: d.id,
          name: d.name,
          price: d.price,
          mrp: d.mrp,
          discount_percent: calcDiscount(d),
        })),
      }]);
      if (error) throw error;
    }

    showInAppDiscountBanner(deals);
    return deals.length;
  }

  function bindNotifyButton(getSupabaseClient, getProducts, getUserContact) {
    const bind = () => {
      const btn =
        document.getElementById("notify-me-btn") ||
        Array.from(document.querySelectorAll("button,a")).find(
          (el) => el.textContent && el.textContent.trim() === "Notify Me"
        );
      if (!btn || btn.dataset.ebuyBound) return;
      btn.dataset.ebuyBound = "1";

      btn.addEventListener("click", async (e) => {
        e.preventDefault();
        const contact = typeof getUserContact === "function" ? getUserContact() : {};
        let saved = {};
        try {
          saved = JSON.parse(localStorage.getItem(OPTIN_KEY) || "{}");
        } catch (_) {}

        const email = contact.email || saved.email || prompt("Heavy discount alerts ke liye email (optional):") || "";
        try {
          const sb = typeof getSupabaseClient === "function" ? getSupabaseClient() : null;
          const prods = typeof getProducts === "function" ? getProducts() : [];
          const count = await subscribeHeavyDeals(
            sb,
            prods,
            String(email).trim(),
            String(contact.phone || saved.phone || "").trim()
          );
          alert(`Alert set! ${count} heavy discount items (40%+ off) ke liye notify kiya jayega.`);
        } catch (err) {
          alert("Alert save nahi ho paya: " + (err.message || err));
        }
      });
    };

    if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", bind);
    } else {
      bind();
    }
  }

  return { calcDiscount, getHeavyDiscountItems, subscribeHeavyDeals, bindNotifyButton };
})();
