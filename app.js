(function () {
  "use strict";

  var cfg = window.EBUY_CONFIG || {};
  var hasUrl = cfg.SUPABASE_URL && String(cfg.SUPABASE_URL).indexOf("https://") === 0;
  var hasKey = cfg.SUPABASE_ANON_KEY && String(cfg.SUPABASE_ANON_KEY).indexOf("PASTE_") !== 0;
  var ready = Boolean(hasUrl && hasKey && window.supabase && window.supabase.createClient);
  var db = ready ? window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY) : null;

  var FALLBACK_IMG = "https://placehold.co/600x400?text=eBuy";
  var products = [];
  var category = "All";
  var cart = [];
  var user = null;
  var isAdmin = false;
  var toastTimer = null;

  try {
    cart = JSON.parse(localStorage.getItem("ebuy_cart") || "[]") || [];
  } catch (e) {
    cart = [];
  }

  function $(id) {
    return document.getElementById(id);
  }

  function money(n) {
    return "\u20B9" + Number(n || 0).toLocaleString("en-IN");
  }

  function esc(s) {
    var div = document.createElement("div");
    div.textContent = s == null ? "" : String(s);
    return div.innerHTML.replace(/"/g, "&quot;").replace(/'/g, "&#39;");
  }

  function jsAttr(s) {
    return String(s == null ? "" : s).replace(/\\/g, "\\\\").replace(/'/g, "\\'");
  }

  function toast(msg) {
    var el = $("toast");
    if (!el) return;
    el.textContent = String(msg || "");
    el.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      el.classList.remove("show");
    }, 2400);
  }

  function modal(html) {
    var body = $("modalBody");
    var m = $("modal");
    if (body) body.innerHTML = html;
    if (m) m.classList.remove("hidden");
  }

  function closeModal() {
    var m = $("modal");
    if (m) m.classList.add("hidden");
  }

  if ($("closeModal")) $("closeModal").onclick = closeModal;
  if ($("modal")) {
    $("modal").onclick = function (e) {
      if (e.target === $("modal")) closeModal();
    };
  }

  function getCartTotal() {
    var i, total = 0;
    for (i = 0; i < cart.length; i++) {
      total += Number(cart[i].price || 0) * Number(cart[i].qty || 1);
    }
    return total;
  }

  function syncLoginLabel() {
    var btn = $("loginBtn");
    if (!btn) return;
    btn.textContent = user ? (user.email ? user.email.split("@")[0] : "Account") : "Login";
  }

  function cartSave() {
    var i, count = 0;
    try {
      localStorage.setItem("ebuy_cart", JSON.stringify(cart));
    } catch (e) {}
    for (i = 0; i < cart.length; i++) {
      count += Number(cart[i].qty || 1);
    }
    if ($("cartCount")) $("cartCount").textContent = String(count);
  }

  function findProductById(id) {
    var i;
    for (i = 0; i < products.length; i++) {
      if (String(products[i].id) === String(id)) return products[i];
    }
    return null;
  }

  function renderCats() {
    var cats = ["All"], seen = {}, i, c, html = "", btns;
    for (i = 0; i < products.length; i++) {
      c = products[i].category || "Other";
      if (!seen[c]) {
        seen[c] = true;
        cats.push(c);
      }
    }
    for (i = 0; i < cats.length; i++) {
      c = cats[i];
      html += '<button type="button" data-cat="' + esc(c) + '" class="' + (category === c ? "active" : "") + '">' + esc(c) + "</button>";
    }
    if ($("categories")) {
      $("categories").innerHTML = html;
      btns = $("categories").querySelectorAll("button");
      for (i = 0; i < btns.length; i++) {
        btns[i].onclick = function () {
          category = this.getAttribute("data-cat");
          renderCats();
          renderProducts();
        };
      }
    }
  }

  function renderProducts() {
    var q = (($("search") && $("search").value) || "").toLowerCase();
    var list = [], i, p, hay, html = "", btns;
    for (i = 0; i < products.length; i++) {
      p = products[i];
      hay = (String(p.name || "") + " " + String(p.description || "") + " " + String(p.category || "")).toLowerCase();
      if ((category === "All" || p.category === category) && hay.indexOf(q) !== -1) {
        list.push(p);
      }
    }
    if ($("resultCount")) $("resultCount").textContent = list.length + " items";
    if (!list.length) {
      html = '<div class="empty">No products found. Admin can add products after login.</div>';
    } else {
      for (i = 0; i < list.length; i++) {
        p = list[i];
        html += '<article class="product">' +
          '<img src="' + esc(p.image_url || FALLBACK_IMG) + '" alt="' + esc(p.name) + '" onerror="this.onerror=null;this.src=\'' + jsAttr(FALLBACK_IMG) + '\'">' +
          '<div class="info"><h3>' + esc(p.name) + "</h3>" +
          '<div class="price">' + money(p.price) + ' <span class="old">' + (p.mrp ? money(p.mrp) : "") + "</span></div>" +
          '<p class="muted">' + esc(p.category || "General") + "</p>" +
          '<button type="button" data-add="' + esc(p.id) + '">Add to cart</button></div></article>';
      }
    }
    if ($("productGrid")) {
      $("productGrid").innerHTML = html;
      btns = $("productGrid").querySelectorAll("[data-add]");
      for (i = 0; i < btns.length; i++) {
        btns[i].onclick = function () {
          addToCart(this.getAttribute("data-add"));
        };
      }
    }
  }

  function addToCart(id) {
    var p = findProductById(id);
    var i, existing = null;
    if (!p) return;
    for (i = 0; i < cart.length; i++) {
      if (String(cart[i].id) === String(id)) {
        existing = cart[i];
        break;
      }
    }
    if (existing) existing.qty = Number(existing.qty || 1) + 1;
    else cart.push({ id: p.id, name: p.name, price: Number(p.price || 0), qty: 1 });
    cartSave();
    toast("Added to cart");
  }

  function checkAdmin(done) {
    isAdmin = false;
    if (!db || !user) {
      syncLoginLabel();
      if (done) done();
      return;
    }
    db.from("profiles").select("role").eq("id", user.id).maybeSingle().then(function (res) {
      isAdmin = Boolean(res && res.data && res.data.role === "admin");
      syncLoginLabel();
      if (done) done();
    }, function () {
      isAdmin = false;
      syncLoginLabel();
      if (done) done();
    });
  }

  function loadProducts(done) {
    if (!db) {
      if ($("productGrid")) {
        $("productGrid").innerHTML = '<div class="empty"><b>Supabase setup pending.</b><br>Open config.js and add your Project URL and Publishable/anon key, then refresh.</div>';
      }
      if (done) done();
      return;
    }
    db.from("products").select("*").eq("active", true).order("created_at", { ascending: false }).then(function (res) {
      if (res && res.error) {
        if ($("productGrid")) {
          $("productGrid").innerHTML = '<div class="empty">Database error: ' + esc(res.error.message) + "<br>Run setup.sql in Supabase SQL Editor.</div>";
        }
        if (done) done();
        return;
      }
      products = (res && res.data) || [];
      renderCats();
      renderProducts();
      if (done) done();
    }, function () {
      if ($("productGrid")) {
        $("productGrid").innerHTML = '<div class="empty">Failed to load products.</div>';
      }
      if (done) done();
    });
  }

  function load() {
    if ($("year")) $("year").textContent = String(new Date().getFullYear());
    cartSave();
    syncLoginLabel();
    loadProducts(function () {
      if (!db || !db.auth) return;
      if (db.auth.getSession) {
        db.auth.getSession().then(function (res) {
          var session = res && res.data && res.data.session;
          user = (session && session.user) || null;
          checkAdmin();
        });
      }
      if (db.auth.onAuthStateChange) {
        db.auth.onAuthStateChange(function (_event, session) {
          user = (session && session.user) || null;
          checkAdmin();
        });
      }
    });
  }

  if ($("searchForm")) {
    $("searchForm").onsubmit = function (e) {
      e.preventDefault();
      renderProducts();
    };
  }
  if ($("search")) $("search").oninput = renderProducts;
  if ($("loginBtn")) $("loginBtn").onclick = showAuth;
  if ($("cartBtn")) $("cartBtn").onclick = showCart;

  function showAuth() {
    var html;
    if (user) {
      html = "<h2>My account</h2><p>" + esc(user.email) + "</p>" +
        '<button type="button" id="orders" class="primary">My orders</button>' +
        (isAdmin ? '<button type="button" id="admin" class="primary">Admin dashboard</button>' : "") +
        '<button type="button" id="logout" class="primary danger">Logout</button>';
      modal(html);
      if ($("logout")) {
        $("logout").onclick = function () {
          var finish = function () {
            user = null;
            isAdmin = false;
            syncLoginLabel();
            closeModal();
            toast("Logged out");
          };
          if (db && db.auth && db.auth.signOut) db.auth.signOut().then(finish, finish);
          else finish();
        };
      }
      if ($("orders")) $("orders").onclick = showOrders;
      if ($("admin") && isAdmin) $("admin").onclick = showAdmin;
      return;
    }

    html = "<h2>Login / Sign up</h2>" +
      "<label>Email</label><input id=\"email\" type=\"email\" placeholder=\"you@example.com\">" +
      "<label>Password</label><input id=\"pass\" type=\"password\" minlength=\"6\" placeholder=\"At least 6 characters\">" +
      '<button type="button" id="signin" class="primary">Login</button>' +
      '<button type="button" id="signup" class="primary">Create account</button>' +
      '<p class="muted">Use the same email and password to sign in later.</p>';
    modal(html);
    if ($("signin")) {
      $("signin").onclick = function () {
        auth(false);
      };
    }
    if ($("signup")) {
      $("signup").onclick = function () {
        auth(true);
      };
    }
  }

  function auth(isSignup) {
    var email, password, req;
    if (!db) return toast("Supabase not configured");
    email = (($("email") && $("email").value) || "").trim();
    password = ($("pass") && $("pass").value) || "";
    if (!email || password.length < 6) return toast("Enter valid email and 6+ character password");
    req = isSignup
      ? db.auth.signUp({ email: email, password: password })
      : db.auth.signInWithPassword({ email: email, password: password });
    req.then(function (r) {
      if (r && r.error) return toast(r.error.message);
      var sessionUser = (r && r.data && r.data.session && r.data.session.user) || (!isSignup && r && r.data && r.data.user) || null;
      user = sessionUser;
      checkAdmin(function () {
        closeModal();
        toast(isSignup ? "Account created. Check email if confirmation is enabled." : "Login successful");
      });
    }, function () {
      toast("Authentication failed");
    });
  }

  function qty(id, delta) {
    var i, next = [];
    for (i = 0; i < cart.length; i++) {
      if (String(cart[i].id) === String(id)) {
        cart[i].qty = Number(cart[i].qty || 1) + delta;
        if (cart[i].qty > 0) next.push(cart[i]);
      } else {
        next.push(cart[i]);
      }
    }
    cart = next;
    cartSave();
    showCart();
  }

  function showCart() {
    var total = getCartTotal();
    var i, x, rows = "", html, body, btns;
    for (i = 0; i < cart.length; i++) {
      x = cart[i];
      rows += '<div class="rowline"><div><b>' + esc(x.name) + "</b><br>" + money(x.price) + " &times; " + x.qty + "</div>" +
        '<div><button type="button" data-minus="' + esc(x.id) + '">&minus;</button> ' + x.qty +
        ' <button type="button" data-plus="' + esc(x.id) + '">+</button>' +
        ' <button type="button" data-remove="' + esc(x.id) + '">&times;</button></div></div>';
    }
    html = "<h2>Your cart</h2>" + (rows || "<p>Your cart is empty.</p>") +
      "<h3>Total: " + money(total) + "</h3>" +
      (cart.length ? '<button type="button" id="checkout" class="primary">Proceed to checkout</button>' : "");
    modal(html);

    body = $("modalBody");
    if (!body) return;
    btns = body.querySelectorAll("[data-minus]");
    for (i = 0; i < btns.length; i++) {
      btns[i].onclick = function () {
        qty(this.getAttribute("data-minus"), -1);
      };
    }
    btns = body.querySelectorAll("[data-plus]");
    for (i = 0; i < btns.length; i++) {
      btns[i].onclick = function () {
        qty(this.getAttribute("data-plus"), 1);
      };
    }
    btns = body.querySelectorAll("[data-remove]");
    for (i = 0; i < btns.length; i++) {
      btns[i].onclick = function () {
        var rid = this.getAttribute("data-remove"), j, next = [];
        for (j = 0; j < cart.length; j++) {
          if (String(cart[j].id) !== String(rid)) next.push(cart[j]);
        }
        cart = next;
        cartSave();
        showCart();
      };
    }
    if ($("checkout")) $("checkout").onclick = checkout;
  }

  function checkout() {
    if (!user) {
      toast("Please login before checkout");
      showAuth();
      return;
    }
    modal(
      "<h2>Delivery details</h2>" +
      '<label>Full name</label><input id="custName" required>' +
      '<label>Mobile number</label><input id="phone" inputmode="numeric" maxlength="10">' +
      '<label>Full address</label><textarea id="address" rows="3"></textarea>' +
      '<label>Payment method</label><select id="payment"><option value="COD">Cash on Delivery</option></select>' +
      '<button type="button" id="placeOrder" class="primary">Place order</button>'
    );
    if ($("placeOrder")) $("placeOrder").onclick = placeOrder;
  }

  function placeOrder() {
    var name, phone, address, total, items = [], i, x;
    if (!db) return toast("Supabase not configured");
    if (!user || !user.id) return toast("Please login before checkout");
    name = (($("custName") && $("custName").value) || "").trim();
    phone = (($("phone") && $("phone").value) || "").trim();
    address = (($("address") && $("address").value) || "").trim();
    if (!name || phone.length !== 10 || !address) {
      return toast("Enter name, 10-digit mobile and full address");
    }
    total = getCartTotal();
    for (i = 0; i < cart.length; i++) {
      x = cart[i];
      items.push({ product_id: x.id, name: x.name, price: x.price, qty: x.qty, quantity: x.qty });
    }
    db.from("orders").insert([{
      user_id: user.id,
      customer_name: name,
      phone: phone,
      address: address,
      items: items,
      total: total,
      payment_method: "COD",
      status: "Pending"
    }]).then(function (res) {
      if (res && res.error) return toast(res.error.message);
      cart = [];
      cartSave();
      closeModal();
      toast("Order placed successfully");
    }, function () {
      toast("Order failed");
    });
  }

  function showOrders() {
    if (!db) return toast("Supabase not configured");
    db.from("orders").select("*").order("created_at", { ascending: false }).then(function (res) {
      var data, i, o, rows = "", amt;
      if (res && res.error) return toast(res.error.message);
      data = (res && res.data) || [];
      for (i = 0; i < data.length; i++) {
        o = data[i];
        amt = o.total != null ? o.total : o.total_amount;
        rows += '<div class="rowline"><div><b>Order #' + esc(o.id) + "</b><br>" +
          '<span class="muted">' + esc(new Date(o.created_at).toLocaleString()) + "</span><br>" +
          esc(o.status) + "</div><b>" + money(amt) + "</b></div>";
      }
      modal("<h2>My orders</h2>" + (rows || "No orders yet."));
    }, function () {
      toast("Failed to load orders");
    });
  }

  function renderStatusSelect(o) {
    var statuses = ["Pending", "Confirmed", "Shipped", "Delivered", "Cancelled"];
    var i, st, sel, opts = "";
    for (i = 0; i < statuses.length; i++) {
      st = statuses[i];
      sel = o.status === st ? ' selected="selected"' : "";
      opts += "<option" + sel + ">" + esc(st) + "</option>";
    }
    return '<select data-status="' + esc(o.id) + '">' + opts + "</select>";
  }

  function showAdmin() {
    if (!isAdmin) return toast("Admin access required");
    if (!db) return toast("Supabase not configured");

    modal(
      "<h2>Admin dashboard</h2>" +
      '<button type="button" id="addProduct" class="primary">+ Add product</button>' +
      '<h3>Products</h3><div id="adminProducts" class="admin-list">Loading...</div>' +
      '<h3>Recent orders</h3><div id="adminOrders" class="admin-list">Loading...</div>'
    );
    if ($("addProduct")) {
      $("addProduct").onclick = function () {
        productForm({});
      };
    }

    db.from("products").select("*").order("created_at", { ascending: false }).then(function (res) {
      var ps = (res && res.data) || [];
      var i, p, html = "", box = $("adminProducts"), editBtns, delBtns;
      if (!box) return;
      for (i = 0; i < ps.length; i++) {
        p = ps[i];
        html += '<div class="rowline"><span>' + esc(p.name) + " &middot; " + money(p.price) + "</span>" +
          '<span><button type="button" data-edit="' + esc(p.id) + '">Edit</button>' +
          '<button type="button" class="danger" data-del="' + esc(p.id) + '">Delete</button></span></div>';
      }
      box.innerHTML = html || "No products";

      editBtns = box.querySelectorAll("[data-edit]");
      for (i = 0; i < editBtns.length; i++) {
        editBtns[i].onclick = function () {
          var id = this.getAttribute("data-edit"), j, found = null;
          for (j = 0; j < ps.length; j++) {
            if (String(ps[j].id) === String(id)) {
              found = ps[j];
              break;
            }
          }
          productForm(found || {});
        };
      }
      delBtns = box.querySelectorAll("[data-del]");
      for (i = 0; i < delBtns.length; i++) {
        delBtns[i].onclick = function () {
          deleteProduct(this.getAttribute("data-del"));
        };
      }
    });

    db.from("orders").select("*").order("created_at", { ascending: false }).limit(30).then(function (res) {
      var os = (res && res.data) || [];
      var i, o, html = "", box = $("adminOrders"), sels, amt;
      if (!box) return;
      for (i = 0; i < os.length; i++) {
        o = os[i];
        amt = o.total != null ? o.total : o.total_amount;
        html += '<div class="rowline"><div><b>#' + esc(o.id) + " &middot; " + money(amt) + "</b><br>" +
          esc(o.customer_name) + " &middot; " + esc(o.phone) + "<br>" +
          '<span class="muted">' + esc(o.address) + "</span><br>Status: " + esc(o.status) + "</div>" +
          renderStatusSelect(o) + "</div>";
      }
      box.innerHTML = html || "No orders";

      sels = box.querySelectorAll("[data-status]");
      for (i = 0; i < sels.length; i++) {
        sels[i].onchange = function () {
          var oid = this.getAttribute("data-status");
          var val = this.value;
          db.from("orders")["update"]({ status: val }).eq("id", oid).then(function (r) {
            toast(r && r.error ? r.error.message : "Order updated");
          }, function () {
            toast("Order update failed");
          });
        };
      }
    });
  }

  function productForm(p) {
    p = p || {};
    modal(
      "<h2>" + (p.id ? "Edit" : "Add") + " product</h2>" +
      '<label>Product name</label><input id="pname" value="' + esc(p.name || "") + '">' +
      '<label>Price (\u20B9)</label><input id="pprice" type="number" min="0" value="' + esc(p.price == null ? "" : p.price) + '">' +
      '<label>MRP (\u20B9, optional)</label><input id="pmrp" type="number" min="0" value="' + esc(p.mrp == null ? "" : p.mrp) + '">' +
      '<label>Category</label><input id="pcat" value="' + esc(p.category || "General") + '">' +
      '<label>Image URL</label><input id="pimg" value="' + esc(p.image_url || "") + '" placeholder="https://...">' +
      '<label>Description</label><textarea id="pdesc">' + esc(p.description || "") + "</textarea>" +
      '<button type="button" id="saveProduct" class="primary">Save product</button>'
    );
    if ($("saveProduct")) {
      $("saveProduct").onclick = function () {
        var v, req;
        if (!db) return toast("Supabase not configured");
        v = {
          name: (($("pname") && $("pname").value) || "").trim(),
          price: Number(($("pprice") && $("pprice").value) || 0),
          mrp: Number(($("pmrp") && $("pmrp").value) || 0) || null,
          category: (($("pcat") && $("pcat").value) || "General").trim() || "General",
          image_url: (($("pimg") && $("pimg").value) || "").trim() || null,
          description: (($("pdesc") && $("pdesc").value) || "").trim(),
          active: true
        };
        if (!v.name || !v.price) return toast("Product name and price required");
        req = p.id ? db.from("products")["update"](v).eq("id", p.id) : db.from("products").insert([v]);
        req.then(function (r) {
          if (r && r.error) return toast(r.error.message);
          loadProducts(function () {
            showAdmin();
            toast("Product saved");
          });
        }, function () {
          toast("Save failed");
        });
      };
    }
  }

  function deleteProduct(id) {
    if (!db) return toast("Supabase not configured");
    if (!confirm("Delete this product?")) return;
    db.from("products")["delete"]().eq("id", id).then(function (r) {
      if (r && r.error) return toast(r.error.message);
      loadProducts(function () {
        showAdmin();
        toast("Product deleted");
      });
    }, function () {
      toast("Delete failed");
    });
  }

  load();
})();
