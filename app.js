(() => {
  const cfg = window.EBUY_CONFIG || {};
  const ready =
    typeof cfg.SUPABASE_URL === "string" &&
    cfg.SUPABASE_URL.startsWith("https://") &&
    typeof cfg.SUPABASE_ANON_KEY === "string" &&
    cfg.SUPABASE_ANON_KEY.length > 0 &&
    !cfg.SUPABASE_ANON_KEY.startsWith("PASTE_");

  const db = ready
    ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY)
    : null;

  let products = [];
  let category = "All";
  let cart = JSON.parse(localStorage.getItem("ebuy_cart") || "[]");
  let user = null;
  let isAdmin = false;

  const $ = (id) => document.getElementById(id);
  const money = (n) => "₹" + Number(n || 0).toLocaleString("en-IN");

  const esc = (s) =>
    String(s ?? "").replace(/[&<>"']/g, (c) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    }[c]));

  let toastTimer = null;
  function toast(msg) {
    const el = $("toast");
    if (!el) return;
    el.textContent = msg;
    el.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => el.classList.remove("show"), 2400);
  }

  function openModal(html) {
    $("modalBody").innerHTML = html;
    $("modal").classList.remove("hidden");
  }

  function closeModal() {
    $("modal").classList.add("hidden");
  }

  $("closeModal").onclick = closeModal;
  $("modal").onclick = (e) => {
    if (e.target === $("modal")) closeModal();
  };

  function cartSave() {
    localStorage.setItem("ebuy_cart", JSON.stringify(cart));
    const count = cart.reduce((sum, item) => sum + Number(item.qty || 0), 0);
    $("cartCount").textContent = count;
  }

  function renderCats() {
    const cats = ["All", ...new Set(products.map((p) => p.category || "Other"))];
    $("categories").innerHTML = cats
      .map(
        (c) =>
          `<button type="button" data-cat="${esc(c)}" class="${category === c ? "active" : ""}">${esc(c)}</button>`
      )
      .join("");

    $("categories")
      .querySelectorAll("button")
      .forEach((btn) => {
        btn.onclick = () => {
          category = btn.dataset.cat;
          renderCats();
          renderProducts();
        };
      });
  }

  function renderProducts() {
    const q = ($("search").value || "").toLowerCase().trim();
    const list = products.filter((p) => {
      const catMatch = category === "All" || p.category === category;
      const text = `${p.name || ""} ${p.description || ""} ${p.category || ""}`.toLowerCase();
      return catMatch && text.includes(q);
    });

    $("resultCount").textContent = `${list.length} items`;

    if (!list.length) {
      $("productGrid").innerHTML =
        '<div class="empty">No products found. Admin can add products after login.</div>';
      return;
    }

    $("productGrid").innerHTML = list
      .map((p) => {
        const img = esc(p.image_url || "https://placehold.co/600x400?text=eBuy");
        const mrpHtml = p.mrp ? ` <span class="old">${money(p.mrp)}</span>` : "";
        return `
          <article class="product">
            <img src="${img}" alt="${esc(p.name)}" onerror="this.src='https://placehold.co/600x400?text=eBuy'">
            <div class="info">
              <h3>${esc(p.name)}</h3>
              <div class="price">${money(p.price)}${mrpHtml}</div>
              <p class="muted">${esc(p.category || "General")}</p>
              <button type="button" data-add="${esc(p.id)}">Add to cart</button>
            </div>
          </article>
        `;
      })
      .join("");

    $("productGrid")
      .querySelectorAll("[data-add]")
      .forEach((btn) => {
        btn.onclick = () => addToCart(btn.dataset.add);
      });
  }

  function addToCart(id) {
    const p = products.find((x) => String(x.id) === String(id));
    if (!p) return;
    const existing = cart.find((x) => String(x.id) === String(id));
    if (existing) {
      existing.qty += 1;
    } else {
      cart.push({ id: p.id, name: p.name, price: Number(p.price || 0), qty: 1 });
    }
    cartSave();
    toast("Added to cart");
  }

  async function load() {
    $("year").textContent = new Date().getFullYear();
    cartSave();

    if (!db) {
      $("productGrid").innerHTML =
        '<div class="empty"><b>Supabase setup pending.</b><br>Open config.js and add your Project URL and Publishable/anon key, then refresh.</div>';
      return;
    }

    const { data, error } = await db
      .from("products")
      .select("*")
      .eq("active", true)
      .order("created_at", { ascending: false });

    if (error) {
      $("productGrid").innerHTML = `<div class="empty">Database error: ${esc(error.message)}<br>Run setup.sql in Supabase SQL Editor.</div>`;
      return;
    }

    products = data || [];
    renderCats();
    renderProducts();

    const { data: sessionData } = await db.auth.getSession();
    user = sessionData?.session?.user || null;
    await checkAdmin();
  }

  async function checkAdmin() {
    isAdmin = false;
    if (!user || !db) return;
    const { data } = await db
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .maybeSingle();
    isAdmin = data?.role === "admin";
  }

  $("searchForm").onsubmit = (e) => {
    e.preventDefault();
    renderProducts();
  };
  $("search").oninput = renderProducts;
  $("loginBtn").onclick = showAuth;

  async function showAuth() {
    if (user) {
      openModal(`
        <h2>My account</h2>
        <p>${esc(user.email)}</p>
        <button id="orders" class="primary">My orders</button>
        ${isAdmin ? '<button id="admin" class="primary">Admin dashboard</button>' : ""}
        <button id="logout" class="primary danger">Logout</button>
      `);
      $("logout").onclick = async () => {
        await db.auth.signOut();
        user = null;
        isAdmin = false;
        closeModal();
        toast("Logged out");
      };
      $("orders").onclick = showOrders;
      if (isAdmin) $("admin").onclick = showAdmin;
      return;
    }

    openModal(`
      <h2>Login / Sign up</h2>
      <label>Email</label>
      <input id="email" type="email" placeholder="you@example.com">
      <label>Password</label>
      <input id="pass" type="password" minlength="6" placeholder="At least 6 characters">
      <button id="signin" class="primary">Login</button>
      <button id="signup" class="primary">Create account</button>
      <p class="muted">Use the same email and password to sign in later.</p>
    `);
    $("signin").onclick = () => auth(false);
    $("signup").onclick = () => auth(true);
  }

  async function auth(isSignup) {
    const email = $("email").value.trim();
    const password = $("pass").value;
    if (!email || password.length < 6) {
      return toast("Enter valid email and 6+ character password");
    }

    const res = isSignup
      ? await db.auth.signUp({ email, password })
      : await db.auth.signInWithPassword({ email, password });

    if (res.error) return toast(res.error.message);
    user = res.data.user;
    await checkAdmin();
    closeModal();
    toast(
      isSignup
        ? "Account created. Check email if confirmation is enabled."
        : "Login successful"
    );
  }

  $("cartBtn").onclick = showCart;

  function showCart() {
    const total = cart.reduce((sum, x) => sum + Number(x.price || 0) * Number(x.qty || 0), 0);
    const itemsHtml = cart.length
      ? cart
          .map(
            (x) => `
              <div class="rowline">
                <div><b>${esc(x.name)}</b><br>${money(x.price)} × ${Number(x.qty)}</div>
                <div>
                  <button type="button" data-minus="${esc(x.id)}">−</button>
                  ${Number(x.qty)}
                  <button type="button" data-plus="${esc(x.id)}">+</button>
                  <button type="button" data-remove="${esc(x.id)}">✕</button>
                </div>
              </div>
            `
          )
          .join("")
      : "<p>Your cart is empty.</p>";

    openModal(`
      <h2>Your cart</h2>
      ${itemsHtml}
      <h3>Total: ${money(total)}</h3>
      ${cart.length ? '<button id="checkout" class="primary">Proceed to checkout</button>' : ""}
    `);

    $("modalBody")
      .querySelectorAll("[data-minus]")
      .forEach((b) => (b.onclick = () => changeQty(b.dataset.minus, -1)));
    $("modalBody")
      .querySelectorAll("[data-plus]")
      .forEach((b) => (b.onclick = () => changeQty(b.dataset.plus, 1)));
    $("modalBody")
      .querySelectorAll("[data-remove]")
      .forEach((b) => {
        b.onclick = () => {
          cart = cart.filter((x) => String(x.id) !== String(b.dataset.remove));
          cartSave();
          showCart();
        };
      });

    if ($("checkout")) $("checkout").onclick = checkout;
  }

  function changeQty(id, delta) {
    const item = cart.find((x) => String(x.id) === String(id));
    if (item) item.qty += delta;
    cart = cart.filter((x) => Number(x.qty) > 0);
    cartSave();
    showCart();
  }

  function checkout() {
    if (!user) {
      toast("Please login before checkout");
      showAuth();
      return;
    }

    openModal(`
      <h2>Delivery details</h2>
      <label>Full name</label>
      <input id="custName" required>
      <label>Mobile number</label>
      <input id="phone" inputmode="numeric" maxlength="10">
      <label>Full address</label>
      <textarea id="address" rows="3"></textarea>
      <label>Payment method</label>
      <select id="payment"><option value="COD">Cash on Delivery</option></select>
      <button id="placeOrder" class="primary">Place order</button>
    `);
    $("placeOrder").onclick = placeOrder;
  }

  async function placeOrder() {
    const name = $("custName").value.trim();
    const phone = $("phone").value.trim();
    const address = $("address").value.trim();

    if (!name || phone.length !== 10 || !address) {
      return toast("Enter name, 10-digit mobile and full address");
    }

    const total = cart.reduce((sum, x) => sum + Number(x.price || 0) * Number(x.qty || 0), 0);
    const items = cart.map((x) => ({
      product_id: x.id,
      name: x.name,
      price: x.price,
      quantity: x.qty
    }));

    const { error } = await db.from("orders").insert({
      user_id: user.id,
      customer_name: name,
      phone,
      address,
      items,
      total,
      payment_method: "COD",
      status: "Pending"
    });

    if (error) return toast(error.message);
    cart = [];
    cartSave();
    closeModal();
    toast("Order placed successfully");
  }

  async function showOrders() {
    const { data, error } = await db
      .from("orders")
      .select("*")
      .order("created_at", { ascending: false });

    if (error) return toast(error.message);

    const rows = (data || [])
      .map(
        (o) => `
          <div class="rowline">
            <div>
              <b>Order #${esc(o.id)}</b><br>
              <span class="muted">${esc(new Date(o.created_at).toLocaleString())}</span><br>
              ${esc(o.status)}
            </div>
            <b>${money(o.total)}</b>
          </div>
        `
      )
      .join("");

    openModal(`<h2>My orders</h2>${rows || "No orders yet."}`);
  }

  async function showAdmin() {
    if (!isAdmin) return toast("Admin access required");

    openModal(`
      <h2>Admin dashboard</h2>
      <button id="addProduct" class="primary">+ Add product</button>
      <h3>Products</h3>
      <div id="adminProducts" class="admin-list">Loading...</div>
      <h3>Recent orders</h3>
      <div id="adminOrders" class="admin-list">Loading...</div>
    `);

    $("addProduct").onclick = () => productForm({});

    const { data: ps } = await db
      .from("products")
      .select("*")
      .order("created_at", { ascending: false });

    $("adminProducts").innerHTML =
      (ps || [])
        .map(
          (p) => `
            <div class="rowline">
              <span>${esc(p.name)} · ${money(p.price)}</span>
              <span>
                <button type="button" data-edit="${esc(p.id)}">Edit</button>
                <button type="button" class="danger" data-del="${esc(p.id)}">Delete</button>
              </span>
            </div>
          `
        )
        .join("") || "No products";

    $("adminProducts")
      .querySelectorAll("[data-edit]")
      .forEach((b) => {
        b.onclick = () => productForm((ps || []).find((p) => String(p.id) === String(b.dataset.edit)) || {});
      });

    $("adminProducts")
      .querySelectorAll("[data-del]")
      .forEach((b) => {
        b.onclick = () => deleteProduct(b.dataset.del);
      });

    const { data: os } = await db
      .from("orders")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(30);

    const statuses = ["Pending", "Confirmed", "Shipped", "Delivered", "Cancelled"];
    $("adminOrders").innerHTML =
      (os || [])
        .map((o) => {
          const opts = statuses
            .map(
              (st) =>
                `<option value="${st}" ${o.status === st ? "selected" : ""}>${st}</option>`
            )
            .join("");
          return `
            <div class="rowline">
              <div>
                <b>#${esc(o.id)} · ${money(o.total)}</b><br>
                ${esc(o.customer_name)} · ${esc(o.phone)}<br>
                <span class="muted">${esc(o.address)}</span><br>
                Status: ${esc(o.status)}
              </div>
              <select data-status="${esc(o.id)}">${opts}</select>
            </div>
          `;
        })
        .join("") || "No orders";

    $("adminOrders")
      .querySelectorAll("[data-status]")
      .forEach((sel) => {
        sel.onchange = async () => {
          const { error } = await db
            .from("orders")
            .update({ status: sel.value })
            .eq("id", sel.dataset.status);
          toast(error ? error.message : "Order updated");
        };
      });
  }

  function productForm(p = {}) {
    openModal(`
      <h2>${p.id ? "Edit" : "Add"} product</h2>
      <label>Product name</label>
      <input id="pname" value="${esc(p.name || "")}">
      <label>Price (₹)</label>
      <input id="pprice" type="number" min="0" value="${esc(p.price ?? "")}">
      <label>MRP (₹, optional)</label>
      <input id="pmrp" type="number" min="0" value="${esc(p.mrp ?? "")}">
      <label>Category</label>
      <input id="pcat" value="${esc(p.category || "General")}">
      <label>Image URL</label>
      <input id="pimg" value="${esc(p.image_url || "")}" placeholder="https://...">
      <label>Description</label>
      <textarea id="pdesc">${esc(p.description || "")}</textarea>
      <button id="saveProduct" class="primary">Save product</button>
    `);

    $("saveProduct").onclick = async () => {
      const v = {
        name: $("pname").value.trim(),
        price: Number($("pprice").value),
        mrp: Number($("pmrp").value) || null,
        category: $("pcat").value.trim() || "General",
        image_url: $("pimg").value.trim() || null,
        description: $("pdesc").value.trim(),
        active: true
      };

      if (!v.name || !v.price) {
        return toast("Product name and price required");
      }

      const r = p.id
        ? await db.from("products").update(v).eq("id", p.id)
        : await db.from("products").insert(v);

      if (r.error) return toast(r.error.message);
      await load();
      showAdmin();
      toast("Product saved");
    };
  }

  async function deleteProduct(id) {
    if (!confirm("Delete this product?")) return;
    const { error } = await db.from("products").delete().eq("id", id);
    if (error) return toast(error.message);
    await load();
    showAdmin();
    toast("Product deleted");
  }

  load();
})();
