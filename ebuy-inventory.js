window.EBUY_INVENTORY = (() => {
  const SAMPLE_CSV =
    "name,category,uan_code,sku,article,size,mrp,price,stock_qty,image_url\n" +
    "Classic Shirt,Fashion,123456,SKU01,ART01,L,1999,1299,25,https://example.com/img.jpg";

  function parseStock(val) {
    if (val === null || val === undefined) return 0;
    const n = parseInt(String(val).replace(/[^\d.-]/g, "").trim(), 10);
    return Number.isFinite(n) && n > 0 ? n : 0;
  }

  function normalizeRows(rows) {
    return (rows || [])
      .map((row) => {
        const clean = {};
        for (const [k, v] of Object.entries(row || {})) {
          clean[String(k).trim().toLowerCase().replace(/\s+/g, "_")] = v;
        }
        const rawStock =
          clean.stock_qty ?? clean.stock ?? clean.quantity ?? clean.qty ?? clean.avail_qty ?? 0;

        return {
          name: String(clean.name || "").trim(),
          category: String(clean.category || "").trim(),
          uan_code: String(clean.uan_code || "").trim() || null,
          sku: String(clean.sku || "").trim() || null,
          article: String(clean.article || "").trim() || null,
          size: String(clean.size || "").trim() || null,
          mrp: Number(clean.mrp) || 0,
          price: Number(clean.price) || 0,
          stock_qty: parseStock(rawStock),
          image_url: String(clean.image_url || "").trim() || null,
        };
      })
      .filter((r) => r.name && r.category);
  }

  function downloadSampleCSV() {
    const blob = new Blob([SAMPLE_CSV], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = "ebuy_products_sample.csv";
    a.click();
    URL.revokeObjectURL(url);
  }

  async function addProduct(sb, form) {
    const payload = {
      name: String(form.name || "").trim(),
      category: String(form.category || "").trim(),
      size: String(form.size || "").trim() || null,
      uan_code: String(form.uan_code || "").trim() || null,
      sku: String(form.sku || "").trim() || null,
      article: String(form.article || "").trim() || null,
      mrp: Number(form.mrp) || 0,
      price: Number(form.price) || 0,
      stock_qty: parseStock(form.stock_qty),
      image_url: String(form.image_url || "").trim() || null,
    };

    const { data, error } = await sb.from("products").insert([payload]).select().single();
    if (error) throw error;
    return data;
  }

  async function bulkUpload(sb, rows) {
    const mapped = normalizeRows(rows);
    if (!mapped.length) throw new Error("No valid rows in upload.");
    const { data, error } = await sb.from("products").insert(mapped).select();
    if (error) throw error;
    return data;
  }

  async function setStock(sb, productId, qty) {
    const safeQty = parseStock(qty);
    const { data, error } = await sb
      .from("products")
      .update({ stock_qty: safeQty })
      .eq("id", productId)
      .select("id, stock_qty")
      .single();
    if (error) throw error;
    return data;
  }

  function canAddToCart(product, currentQty, addQty = 1) {
    const avail = parseStock(product?.stock_qty);
    if (avail <= 0) return { ok: false, reason: "Out of Stock" };
    if ((currentQty || 0) + addQty > avail) {
      return { ok: false, reason: `Only ${avail} left in stock` };
    }
    return { ok: true, maxStock: avail };
  }

  async function placeOrderAtomic(sb, { name, email, paymentMethod, address, items }) {
    const payloadItems = (items || []).map((i) => ({
      product_id: String(i.id ?? i.product_id),
      qty: Math.max(1, parseInt(i.qty, 10) || 1),
    }));

    const { data, error } = await sb.rpc("place_order_atomic", {
      p_customer_name: name,
      p_customer_email: email,
      p_payment_method: paymentMethod,
      p_address: address || {},
      p_items: payloadItems,
    });

    if (error) {
      if (String(error.message || "").includes("INSUFFICIENT_STOCK")) {
        return { ok: false, code: "INSUFFICIENT_STOCK" };
      }
      throw error;
    }
    return { ok: true, order: data };
  }

  async function restoreOrderStock(sb, orderId) {
    const { data, error } = await sb.rpc("restore_order_stock", { p_order_id: orderId });
    if (error) throw error;
    return data;
  }

  return {
    parseStock,
    normalizeRows,
    downloadSampleCSV,
    addProduct,
    bulkUpload,
    setStock,
    canAddToCart,
    placeOrderAtomic,
    restoreOrderStock,
  };
})();
