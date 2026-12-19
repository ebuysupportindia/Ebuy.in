(function () {
  const HOUSE_ID = "chk-house";
  const STREET_ID = "chk-street";
  const LANDMARK_ID = "chk-landmark";
  const WRAP_ID = "chk-extra-address-wrap";

  function readAddressParts() {
    const house = (document.getElementById(HOUSE_ID)?.value || "").trim();
    const street = (document.getElementById(STREET_ID)?.value || "").trim();
    const landmarkRaw = (document.getElementById(LANDMARK_ID)?.value || "").trim();
    const landmark = landmarkRaw ? `Near ${landmarkRaw.replace(/^near\s+/i, "")}` : "";
    return { house, street, landmark };
  }

  function buildCombinedAddress(areaText) {
    const { house, street, landmark } = readAddressParts();
    const area = (areaText || "").trim();
    return [house, street, landmark, area]
      .filter(Boolean)
      .join(", ")
      .replace(/\s+,/g, ",");
  }

  function findAreaInput() {
    return document.querySelector(
      "#chk-address, #checkout-address, #customer-address, textarea[name='address'], textarea[placeholder*='Address' i], input[name='address']"
    );
  }

  function injectAddressFields() {
    if (document.getElementById(WRAP_ID)) return;

    const areaField = findAreaInput();
    if (!areaField) return;

    areaField.id = areaField.id || "chk-address";

    const wrap = document.createElement("div");
    wrap.id = WRAP_ID;
    wrap.className = "space-y-2.5 mb-2.5";
    wrap.innerHTML = `
      <div class="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
        <div>
          <label for="${HOUSE_ID}" class="block text-xs font-bold text-slate-700 mb-1">House / Flat / Building No. *</label>
          <input id="${HOUSE_ID}" type="text" required placeholder="e.g. H.No. 45, 2nd Floor"
            class="w-full px-3.5 py-2.5 border border-slate-300 rounded-xl text-sm outline-none focus:border-[#2874f0]" />
        </div>
        <div>
          <label for="${STREET_ID}" class="block text-xs font-bold text-slate-700 mb-1">Street / Gali No. *</label>
          <input id="${STREET_ID}" type="text" required placeholder="e.g. Street No. 4, East School Block"
            class="w-full px-3.5 py-2.5 border border-slate-300 rounded-xl text-sm outline-none focus:border-[#2874f0]" />
        </div>
      </div>
      <div>
        <label for="${LANDMARK_ID}" class="block text-xs font-bold text-slate-700 mb-1">Nearby Landmark (Optional)</label>
        <input id="${LANDMARK_ID}" type="text" placeholder="e.g. Near Shiv Mandir / Metro Gate 2"
          class="w-full px-3.5 py-2.5 border border-slate-300 rounded-xl text-sm outline-none focus:border-[#2874f0]" />
      </div>
    `;

    const parent = areaField.closest("div")?.parentNode || areaField.parentNode;
    const anchor = areaField.closest("div") || areaField;
    if (parent && anchor) {
      parent.insertBefore(wrap, anchor);
    }

    const label = (areaField.closest("div") || areaField.parentElement)?.querySelector("label");
    if (label && /full delivery address/i.test(label.textContent || "")) {
      label.textContent = "Area / Colony / Sector *";
    }
  }

  function patchSupabaseOrdersInsert() {
    const sb = window.supabase;
    if (!sb || typeof sb.createClient !== "function" || sb.__ebuyAddressPatched) return;
    sb.__ebuyAddressPatched = true;

    const origCreateClient = sb.createClient.bind(sb);
    sb.createClient = function (...args) {
      const client = origCreateClient(...args);
      const origFrom = client.from.bind(client);

      client.from = function (table) {
        const builder = origFrom(table);
        if (table !== "orders") return builder;

        const origInsert = builder.insert.bind(builder);
        builder.insert = function (rows, opts) {
          const transformRow = (row) => {
            if (!row || typeof row !== "object") return row;
            const areaVal = row.address || findAreaInput()?.value || "";
            const combined = buildCombinedAddress(areaVal);
            const { house, street } = readAddressParts();

            if ((house || street) && combined) {
              return { ...row, address: combined };
            }
            return row;
          };

          const payload = Array.isArray(rows) ? rows.map(transformRow) : transformRow(rows);
          return origInsert(payload, opts);
        };

        return builder;
      };

      return client;
    };
  }

  function bindValidation() {
    document.addEventListener(
      "submit",
      (e) => {
        const houseEl = document.getElementById(HOUSE_ID);
        const streetEl = document.getElementById(STREET_ID);
        if (!houseEl || !streetEl) return;

        const form = e.target;
        if (!form || !form.contains(houseEl)) return;

        if (!houseEl.value.trim() || !streetEl.value.trim()) {
          e.preventDefault();
          e.stopImmediatePropagation();
          alert("Please enter House / Flat No. and Street / Gali No.");
          (!houseEl.value.trim() ? houseEl : streetEl).focus();
        }
      },
      true
    );
  }

  patchSupabaseOrdersInsert();
  bindValidation();

  const startObserver = () => {
    injectAddressFields();
    if (!document.body) return;
    const obs = new MutationObserver(() => injectAddressFields());
    obs.observe(document.body, { childList: true, subtree: true });
  };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", startObserver);
  } else {
    startObserver();
  }
})();
