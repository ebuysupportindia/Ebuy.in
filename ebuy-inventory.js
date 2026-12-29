window.EBUY_INVENTORY = (function () {
  var SAMPLE_CSV =
    "name,category,uan_code,sku,article,size,mrp,price,stock_qty,image_url\n" +
    "Classic Shirt,Fashion,123456,SKU01,ART01,L,1999,1299,25,https://example.com/img.jpg";

  function parseStock(val) {
    if (val === null || val === undefined) return 0;
    var n = parseInt(String(val).replace(/[^\d.-]/g, "").replace(/^\s+|\s+$/g, ""), 10);
    return isFinite(n) && n > 0 ? n : 0;
  }

  function pickStockRaw(clean) {
    var keys = ["stock_qty", "stock", "quantity", "qty", "avail_qty"];
    var i;
    for (i = 0; i < keys.length; i++) {
      var k = keys[i];
      if (clean[k] !== undefined && clean[k] !== null && clean[k] !== "") {
        return clean[k];
      }
    }
    return 0;
  }

  function normalizeRows(rows) {
    var list = rows || [];
    var out = [];
    var i;
    for (i = 0; i < list.length; i++) {
      var row = list[i] || {};
      var clean = {};
      var prop;
      for (prop in row) {
        if (Object.prototype.hasOwnProperty.call(row, prop)) {
          var normKey = String(prop)
            .replace(/^\s+|\s+$/g, "")
            .toLowerCase()
            .replace(/\s+/g, "_");
          clean[normKey] = row[prop];
        }
      }

      var rawStock = pickStockRaw(clean);
      var item = {
        name: String(clean.name || "").replace(/^\s+|\s+$/g, ""),
        category: String(clean.category || "").replace(/^\s+|\s+$/g, ""),
        uan_code: String(clean.uan_code || "").replace(/^\s+|\s+$/g, "") || null,
        sku: String(clean.sku || "").replace(/^\s+|\s+$/g, "") || null,
        article: String(clean.article || "").replace(/^\s+|\s+$/g, "") || null,
        size: String(clean.size || "").replace(/^\s+|\s+$/g, "") || null,
        mrp: Number(clean.mrp) || 0,
        price: Number(clean.price) || 0,
        stock_qty: parseStock(rawStock),
        image_url: String(clean.image_url || "").replace(/^\s+|\s+$/g, "") || null
      };

      if (item.name && item.category) {
        out.push(item);
      }
    }
    return out;
  }

  function downloadSampleCSV() {
    var blob = new Blob([SAMPLE_CSV], { type: "text/csv;charset=utf-8;" });
    var url = URL.createObjectURL(blob);
    var a = document.createElement("a");
    a.href = url;
    a.download = "ebuy_products_sample.csv";
    a.click();
    URL.revokeObjectURL(url);
  }

  function addProduct(sb, form) {
    var payload = {
      name: String(form.name || "").replace(/^\s+|\s+$/g, ""),
      category: String(form.category || "").replace(/^\s+|\s+$/g, ""),
      size: String(form.size || "").replace(/^\s+|\s+$/g, "") || null,
      uan_code: String(form.uan_code || "").replace(/^\s+|\s+$/g, "") || null,
      sku: String(form.sku || "").replace(/^\s+|\s+$/g, "") || null,
      article: String(form.article || "").replace(/^\s+|\s+$/g, "") || null,
      mrp: Number(form.mrp) || 0,
      price: Number(form.price) || 0,
      stock_qty: parseStock(form.stock_qty),
      image_url: String(form.image_url || "").replace(/^\s+|\s+$/g, "") || null
    };

    return sb
      .from("products")
      .insert([payload])
      .select()
      .single()
      .then(function (res) {
        if (res && res.error) throw res.error;
        return res.data;
      });
  }

  function bulkUpload(sb, rows) {
    var mapped = normalizeRows(rows);
    if (!mapped.length) {
      return Promise.reject(new Error("No valid rows in upload."));
    }
    return sb
      .from("products")
      .insert(mapped)
      .select()
      .then(function (res) {
        if (res && res.error) throw res.error;
        return res.data;
      });
  }

  function setStock(sb, productId, qty) {
    var safeQty = parseStock(qty);
    return sb
      .from("products")
      ["update"]({ stock_qty: safeQty })
      .eq("id", productId)
      .select("id, stock_qty")
      .single()
      .then(function (res) {
        if (res && res.error) throw res.error;
        return res.data;
      });
  }

  function canAddToCart(product, currentQty, addQty) {
    var step = addQty === undefined ? 1 : addQty;
    var avail = parseStock(product ? product.stock_qty : 0);
    if (avail <= 0) return { ok: false, reason: "Out of Stock" };
    if ((currentQty || 0) + step > avail) {
      return { ok: false, reason: "Only " + avail + " left in stock" };
    }
    return { ok: true, maxStock: avail };
  }

  function placeOrderAtomic(sb, opts) {
    var cfg = opts || {};
    var srcItems = cfg.items || [];
    var payloadItems = [];
    var i;
    for (i = 0; i < srcItems.length; i++) {
      var it = srcItems[i] || {};
      var pid = it.id !== undefined && it.id !== null ? it.id : it.product_id;
      payloadItems.push({
        product_id: String(pid),
        qty: Math.max(1, parseInt(it.qty, 10) || 1)
      });
    }

    return sb
      .rpc("place_order_atomic", {
        p_customer_name: cfg.name,
        p_customer_email: cfg.email,
        p_payment_method: cfg.paymentMethod,
        p_address: cfg.address || {},
        p_items: payloadItems
      })
      .then(function (res) {
        if (res && res.error) {
          if (String(res.error.message || "").indexOf("INSUFFICIENT_STOCK") !== -1) {
            return { ok: false, code: "INSUFFICIENT_STOCK" };
          }
          throw res.error;
        }
        return { ok: true, order: res.data };
      });
  }

  function restoreOrderStock(sb, orderId) {
    return sb
      .rpc("restore_order_stock", { p_order_id: orderId })
      .then(function (res) {
        if (res && res.error) throw res.error;
        return res.data;
      });
  }

  return {
    parseStock: parseStock,
    normalizeRows: normalizeRows,
    downloadSampleCSV: downloadSampleCSV,
    addProduct: addProduct,
    bulkUpload: bulkUpload,
    setStock: setStock,
    canAddToCart: canAddToCart,
    placeOrderAtomic: placeOrderAtomic,
    restoreOrderStock: restoreOrderStock
  };
})();
