<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>eBuy.in — Store, Orders &amp; Invoice</title>
  <link rel="manifest" href="manifest.json" />
  <meta name="theme-color" content="#2874f0" />
  <link rel="preconnect" href="https://cdn.tailwindcss.com" />
  <link rel="preconnect" href="https://cdn.jsdelivr.net" />
  <link rel="preconnect" href="https://unpkg.com" />
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <script defer src="https://cdn.jsdelivr.net/npm/@emailjs/browser@4/dist/email.min.js"></script>
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
  <script defer src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
  <script src="config.js"></script>
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap');
    body { font-family: 'Inter', sans-serif; background-color: #f1f5f9; overflow-x: hidden; }
    .no-scrollbar::-webkit-scrollbar { display: none; }
    .no-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
    #google-map-canvas,
    #picked-coords-row,
    #picked-coords-label,
    #picked-map-link-wrap,
    #merchant-upi-card,
    #store-upi-display,
    #upi-utr-section,
    #ebuy-toast,
    #payment-mode-hint {
      display: none !important;
    }
    @keyframes hurrayPop {
      0% { transform: translate(-50%, -50%) scale(0.72); opacity: 0; }
      65% { transform: translate(-50%, -50%) scale(1.06); opacity: 1; }
      100% { transform: translate(-50%, -50%) scale(1); opacity: 1; }
    }
    .hurray-pop { animation: hurrayPop 0.32s cubic-bezier(0.22, 1, 0.36, 1) forwards; }

    /* Smart Order Success Popup */
    #ebuy-order-success-popup {
      opacity: 0;
      transform: translateY(-18px) scale(0.96);
      transition: opacity 0.25s ease, transform 0.32s cubic-bezier(0.16, 1, 0.3, 1);
      pointer-events: none;
    }
    #ebuy-order-success-popup.success-open {
      opacity: 1;
      transform: translateY(0) scale(1);
      pointer-events: auto;
    }

    /* Myntra-style Notification Slide Down / Slide Up */
    #ebuy-promo-stack {
      transform: translateY(-135%);
      opacity: 0;
      transition: transform 0.36s cubic-bezier(0.16, 1, 0.3, 1), opacity 0.25s ease;
      pointer-events: none;
    }
    #ebuy-promo-stack.promo-open {
      transform: translateY(0);
      opacity: 1;
      pointer-events: auto;
    }

    /* Coupon Pill/Box Style */
    .coupon-dashed-chip {
      position: relative;
      display: inline-flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      gap: 2px;
      flex: 1 1 0;
      min-width: 128px;
      padding: 8px 12px;
      border-radius: 8px;
      border: 1.25px dashed #5eead4;
      background: #e6f7f5;
      color: #0f172a;
      font-size: 11px;
      font-weight: 800;
      letter-spacing: 0.04em;
      line-height: 1.15;
      transition: transform 0.15s ease, background-color 0.15s ease, box-shadow 0.15s ease, border-color 0.15s ease;
    }
    .coupon-dashed-chip:hover {
      background: #ccf5f0;
      border-color: #14b8a6;
      transform: translateY(-1px);
    }
    .coupon-dashed-chip .coupon-cond {
      font-size: 9.5px;
      font-weight: 700;
      letter-spacing: 0.01em;
      color: #0f766e;
    }
    .coupon-dashed-chip.coupon-active {
      border-style: solid;
      border-color: #0d9488;
      background: #0f766e;
      color: #ffffff;
      box-shadow: 0 4px 12px rgba(15, 118, 110, 0.22);
    }
    .coupon-dashed-chip.coupon-active .coupon-cond {
      color: #ccfbf1;
    }
    .coupon-dashed-chip.coupon-used {
      border-style: dashed;
      border-color: #cbd5e1;
      background: #f8fafc;
      color: #94a3b8;
      opacity: 0.78;
    }
    .coupon-dashed-chip.coupon-used .coupon-cond {
      color: #94a3b8;
    }
    .coupon-circle-badge {
      display: none;
    }

    /* Flipkart-style Gift Voucher Card (Collapsible Slide-Down) */
    .fk-voucher-card {
      background: linear-gradient(135deg, #eff6ff 0%, #ffffff 58%, #fefce8 100%);
      border: 1.5px solid #93c5fd;
    }
    .fk-voucher-pill {
      background: #ffe500;
      color: #0f172a;
      border: 1px solid #facc15;
    }
    .fk-voucher-body {
      max-height: 0;
      opacity: 0;
      overflow: hidden;
      transition: max-height 0.32s cubic-bezier(0.16, 1, 0.3, 1), opacity 0.22s ease, margin-top 0.22s ease;
      margin-top: 0;
    }
    .fk-voucher-card.is-open .fk-voucher-body {
      max-height: 280px;
      opacity: 1;
      margin-top: 10px;
    }
    .fk-voucher-chevron {
      transition: transform 0.25s ease;
    }
    .fk-voucher-card.is-open .fk-voucher-chevron {
      transform: rotate(180deg);
    }

    @keyframes paymentPulse {
      0%, 100% { box-shadow: 0 0 0 0 rgba(245, 158, 11, 0.45); }
      50% { box-shadow: 0 0 0 6px rgba(245, 158, 11, 0); }
    }
    .payment-mode-alert {
      border-color: #f59e0b !important;
      animation: paymentPulse 1.4s ease-in-out infinite;
    }
    .field-missing-focus {
      border-color: #dc2626 !important;
      background-color: #fef2f2 !important;
      box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.16) !important;
    }
  </style>
</head>
<body class="text-slate-900 pb-24">

  <!-- Custom Non-URL Toast Popup (hidden) -->
  <div id="ebuy-toast" class="hidden fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-[70] px-6 py-4 rounded-2xl bg-gradient-to-r from-[#2874f0] to-[#1d4ed8] text-white text-sm font-extrabold shadow-2xl border border-blue-200/50 max-w-[92vw] text-center" style="display:none !important;"></div>

  <!-- Smart Order Success Popup -->
  <div id="ebuy-order-success-popup" class="fixed top-4 inset-x-3 z-[85] max-w-md mx-auto hidden">
    <div class="bg-slate-950 text-white rounded-2xl shadow-2xl border border-emerald-400/40 overflow-hidden">
      <div class="h-1 bg-gradient-to-r from-emerald-400 via-[#ffe500] to-[#2874f0]"></div>
      <div class="p-4 flex items-center gap-3.5">
        <div class="w-11 h-11 rounded-2xl bg-emerald-500/20 border border-emerald-400/50 text-emerald-300 flex items-center justify-center text-xl font-black shrink-0">
          &#10003;
        </div>
        <div class="min-w-0 flex-1">
          <div class="flex items-center gap-2">
            <span class="text-sm font-extrabold tracking-tight text-white">Order Placed Successfully</span>
            <span id="success-popup-mode" class="px-2 py-0.5 rounded-full bg-[#ffe500] text-slate-950 text-[9px] font-extrabold uppercase">COD</span>
          </div>
          <p id="success-popup-sub" class="text-[11px] text-slate-300 mt-0.5 truncate">eBuy.in &bull; Invoice generated</p>
        </div>
        <button type="button" onclick="dismissOrderSuccessPopup()" class="text-slate-400 hover:text-white text-lg font-bold px-1.5 leading-none">&times;</button>
      </div>
    </div>
  </div>

  <!-- Dil Se Specials Notification Stack (80% OFF Red Banner Theme) -->
  <div id="ebuy-promo-stack" class="fixed top-3 inset-x-2.5 z-[75] max-w-lg mx-auto">
    <div class="bg-[#fef2f2] border-2 border-[#dc2626] rounded-2xl shadow-2xl overflow-hidden text-slate-900">
      <div class="px-5 py-3.5 flex items-center justify-between bg-gradient-to-r from-[#b91c1c] via-[#dc2626] to-[#ef4444] border-b border-red-900/30">
        <div class="flex items-center gap-2.5 min-w-0">
          <span class="w-8 h-8 rounded-full bg-[#fde047] text-[#1d4ed8] text-lg font-black flex items-center justify-center shrink-0 shadow-sm leading-none italic">e</span>
          <span class="text-sm font-extrabold text-white truncate">eBuy.in &bull; Dil Se Specials</span>
        </div>
        <button type="button" onclick="dismissPromoStack()" class="text-white/90 hover:text-[#fde047] text-sm font-extrabold px-2 py-1">&#9650;</button>
      </div>
      <div id="ebuy-promo-items" class="divide-y divide-red-200"></div>
    </div>
  </div>

  <!-- Top Flipkart-Style Header -->
  <header class="sticky top-0 z-30 bg-gradient-to-b from-[#2874f0] via-[#4d8ff7] to-[#dcebff] px-3 pt-2.5 pb-3 shadow-xs">
    <div class="max-w-6xl mx-auto space-y-2.5">
      <div class="grid grid-cols-4 gap-2">
        <button onclick="goHome()" class="bg-[#ffe500] text-slate-900 rounded-xl py-2 px-1 text-center shadow-xs border border-yellow-300 active:scale-[0.98] transition-transform">
          <div class="text-sm font-extrabold leading-none">eBuy</div>
          <div class="text-[10px] font-bold mt-0.5">Store</div>
        </button>
        <button onclick="openMinutesEssentials()" class="bg-white text-slate-900 rounded-xl py-2 px-1 text-center shadow-xs active:scale-[0.98] transition-transform">
          <div class="text-[11px] font-extrabold bg-rose-600 text-white rounded px-1.5 inline-block">10</div>
          <div class="text-[10px] font-bold mt-0.5">Minutes</div>
        </button>
        <button onclick="openStyleCategory()" class="bg-white text-slate-900 rounded-xl py-2 px-1 text-center shadow-xs active:scale-[0.98] transition-transform">
          <div class="text-xs font-extrabold text-blue-700">&#8986;</div>
          <div class="text-[10px] font-bold mt-0.5">Style</div>
        </button>
        <button onclick="openDiscountPage(1)" class="bg-white text-slate-900 rounded-xl py-2 px-1 text-center shadow-xs active:scale-[0.98] transition-transform">
          <div class="text-xs font-extrabold text-emerald-700">% OFF</div>
          <div class="text-[10px] font-bold mt-0.5">Deals 365</div>
        </button>
      </div>

      <div class="flex items-center justify-between gap-2 text-xs text-slate-900 px-0.5">
        <button onclick="openCheckout()" class="flex items-center gap-1.5 min-w-0 text-left">
          <span class="font-bold shrink-0">HOME</span>
          <span id="header-address-label" class="truncate font-medium text-slate-800">Pick delivery location...</span>
          <span class="font-bold shrink-0">&rsaquo;</span>
        </button>
        <div class="flex items-center gap-1.5 shrink-0">
          <button id="install-app-btn" onclick="installPwaApp()" class="hidden px-2 py-0.5 text-[10px] font-bold bg-[#2874f0] text-white rounded-full">
            Install
          </button>
          <button id="auth-btn" onclick="openAuthModal()" class="max-w-[92px] truncate px-2.5 py-0.5 text-[10px] font-bold bg-white text-[#2874f0] border border-blue-200 rounded-full">
            Login
          </button>
          <button id="header-logout-btn" onclick="logoutUser()" class="hidden px-2 py-0.5 text-[10px] font-bold bg-white/90 hover:bg-rose-50 text-rose-600 border border-rose-200 rounded-full shrink-0">
            Logout
          </button>
        </div>
      </div>

      <div class="bg-white border-2 border-[#2874f0] rounded-xl px-3 py-2 flex items-center gap-2 shadow-xs">
        <span class="text-slate-400 text-sm">&#128269;</span>
        <input id="search-input" type="text" oninput="applyProductFilters()" placeholder="Search for Products, SKU, Men, Shoes..."
          class="w-full text-sm outline-none bg-transparent text-slate-900" />
        <button onclick="document.getElementById('search-input').value='';applyProductFilters();" class="text-xs text-slate-400 font-bold">&times;</button>
      </div>
    </div>
  </header>

  <main class="max-w-6xl mx-auto px-3 pt-3 space-y-4">

    <section class="bg-white rounded-2xl p-2.5 border border-slate-200">
      <div id="category-list" class="flex gap-3 overflow-x-auto no-scrollbar pb-0.5"></div>
    </section>

    <section class="space-y-2">
      <div id="promo-carousel" onscroll="updateCarouselDots()" class="flex gap-3 overflow-x-auto no-scrollbar snap-x snap-mandatory">
        <div onclick="openDiscountPage(1)" class="snap-start min-w-[88%] sm:min-w-[65%] rounded-2xl bg-gradient-to-r from-[#b91c1c] via-[#dc2626] to-[#ef4444] text-white p-5 flex items-center justify-between shadow-sm cursor-pointer active:scale-[0.99] transition-transform">
          <div>
            <p class="text-xs font-extrabold tracking-wide">Get everything in <span class="text-yellow-300">MINUTES</span></p>
            <div class="mt-2 leading-none">
              <span class="text-[11px] font-bold text-yellow-200 uppercase">UP TO</span>
              <div class="text-4xl font-extrabold text-yellow-300">80%</div>
              <div class="text-lg font-extrabold text-yellow-300">OFF</div>
            </div>
            <span class="inline-block mt-2.5 text-[11px] font-bold bg-white/20 hover:bg-white/30 px-2.5 py-1 rounded-full">
              Shop your essentials &rarr;
            </span>
          </div>
          <div class="w-24 h-24 rounded-2xl bg-white/15 border border-white/25 flex items-center justify-center text-4xl shrink-0">
            &#128722;
          </div>
        </div>

        <div onclick="openMobileAccessoriesPage()" class="snap-start min-w-[82%] sm:min-w-[50%] rounded-2xl bg-gradient-to-r from-slate-950 via-slate-900 to-blue-950 text-white p-5 flex flex-col justify-between shadow-sm cursor-pointer active:scale-[0.99] transition-transform">
          <div class="flex items-center justify-between gap-2">
            <span class="text-[10px] font-bold uppercase tracking-wider text-cyan-300">NEW LAUNCH</span>
            <span class="text-[10px] font-extrabold bg-white/15 text-cyan-200 px-2 py-0.5 rounded-full">ACCESSORIES</span>
          </div>
          <div>
            <h3 class="text-xl font-extrabold leading-tight">Mobile Accessories</h3>
            <p class="text-xs text-slate-300 mt-1">Chargers, Cables, Cases &amp; Audio &bull; 18% GST Invoice</p>
          </div>
        </div>
      </div>

      <div id="carousel-dots" class="flex items-center justify-center gap-1.5">
        <span class="w-8 h-1.5 rounded-full bg-slate-800 transition-all"></span>
        <span class="w-1.5 h-1.5 rounded-full bg-slate-300 transition-all"></span>
      </div>
    </section>

    <section class="bg-gradient-to-b from-[#d62235] via-[#e12e43] to-[#f43f5e] rounded-2xl p-3.5 text-white shadow-sm">
      <div class="flex items-center justify-between mb-3">
        <h2 class="text-base font-extrabold tracking-tight">Still looking for these?</h2>
        <button onclick="triggerSampleOfferNotification()" class="text-[11px] font-bold bg-white/20 hover:bg-white/30 px-2.5 py-1 rounded-lg">
          Notify Me
        </button>
      </div>
      <div id="spotlight-row" class="flex gap-2.5 overflow-x-auto no-scrollbar pb-1"></div>
    </section>

    <section class="bg-white rounded-2xl p-3.5 border border-slate-200">
      <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
        <div>
          <h2 id="active-section-title" class="text-base font-extrabold">All Categories</h2>
          <span id="product-count-badge" class="text-[11px] text-slate-500 font-semibold">0 items</span>
        </div>
        <select id="sort-select" onchange="applyProductFilters()" class="px-2.5 py-1.5 text-xs font-semibold bg-slate-50 border border-slate-300 rounded-xl">
          <option value="newest">Sort: Latest</option>
          <option value="price-low">Price: Low to High</option>
          <option value="price-high">Price: High to Low</option>
          <option value="discount">Biggest Discount</option>
        </select>
      </div>

      <div id="status-box" class="hidden bg-slate-50 border border-slate-200 rounded-xl p-4 mb-3">
        <p id="status-title" class="font-bold text-sm">Loading...</p>
        <p id="status-desc" class="text-xs text-slate-500 mt-0.5"></p>
      </div>

      <div id="products-grid" class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3"></div>
    </section>
  </main>

  <nav class="fixed bottom-0 inset-x-0 z-30 bg-white border-t border-slate-200 px-2 py-1.5">
    <div class="max-w-6xl mx-auto grid grid-cols-4 text-center text-[11px] font-bold">
      <button onclick="goHome()" class="flex flex-col items-center text-[#2874f0]">
        <span class="text-lg leading-none">&#8962;</span>
        <span>Home</span>
      </button>
      <button onclick="document.getElementById('category-list').scrollIntoView({behavior:'smooth'})" class="flex flex-col items-center text-slate-600">
        <span class="text-lg leading-none">&#8862;</span>
        <span>Categories</span>
      </button>
      <button onclick="openMyOrders()" class="flex flex-col items-center text-slate-600">
        <span class="text-lg leading-none">&#128100;</span>
        <span>Orders</span>
      </button>
      <button onclick="toggleCart(true)" class="relative flex flex-col items-center text-slate-600">
        <span class="text-lg leading-none">&#128722;</span>
        <span>Cart</span>
        <span id="cart-count" class="absolute -top-0.5 right-5 bg-[#2874f0] text-white text-[10px] font-extrabold px-1.5 rounded-full">0</span>
      </button>
    </div>
  </nav>

  <!-- Login / Signup Modal (Supabase Auth Email OTP via Gmail SMTP) -->
  <div id="auth-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-3 sm:p-4">
    <div onclick="closeAuthModal()" class="absolute inset-0 bg-black/50"></div>
    <div class="relative bg-white w-full max-w-sm rounded-2xl p-5 shadow-xl z-10 max-h-[90dvh] overflow-y-auto">
      <div class="flex justify-between items-center mb-3">
        <h3 class="text-lg font-extrabold">Login / Signup (Email OTP)</h3>
        <button onclick="closeAuthModal()" class="text-xl font-bold text-slate-400">&times;</button>
      </div>
      <div id="otp-step-1" class="space-y-2.5">
        <div>
          <label class="text-xs font-semibold text-slate-600">Customer Name (for Signup / Invoice)</label>
          <input id="auth-name" type="text" placeholder="Full Name" class="w-full mt-1 px-3 py-2 border rounded-xl text-sm" />
        </div>
        <div>
          <label class="text-xs font-semibold text-slate-600">Mobile Number</label>
          <input id="auth-phone" type="tel" pattern="[0-9]{10}" placeholder="10-digit mobile number" class="w-full mt-1 px-3 py-2 border rounded-xl text-sm" />
        </div>
        <div>
          <label class="text-xs font-semibold text-slate-600">Email Address *</label>
          <input id="auth-email" type="email" required placeholder="customer@example.com" class="w-full mt-1 px-3 py-2 border rounded-xl text-sm" />
        </div>
        <button onclick="sendEmailOtp()" id="send-otp-btn" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white font-bold py-2.5 rounded-xl text-sm">
          Send Login OTP to Email
        </button>
      </div>
      <div id="otp-step-2" class="hidden mt-3 space-y-2.5">
        <p class="text-xs text-blue-900 bg-blue-50 border border-blue-200 p-2.5 rounded-xl leading-relaxed">
          6-digit OTP sent to <strong id="otp-sent-email"></strong>. Please check your inbox or spam folder (valid for 5 minutes).
        </p>
        <input id="auth-otp" type="text" inputmode="numeric" maxlength="6" placeholder="Enter 6-digit OTP" class="w-full px-3 py-2 border rounded-xl text-sm tracking-widest font-bold text-center" />
        <button onclick="verifyEmailOtp()" id="verify-otp-btn" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white font-bold py-2.5 rounded-xl text-sm">
          Verify OTP &amp; Login
        </button>
        <div class="flex items-center justify-between gap-2 pt-0.5">
          <button type="button" onclick="sendEmailOtp()" id="resend-otp-btn" class="text-xs font-bold text-[#2874f0] hover:underline">
            Resend OTP
          </button>
          <button type="button" onclick="backToOtpStep1()" class="text-xs text-slate-500 hover:underline">
            Change Email / Details
          </button>
        </div>
      </div>
    </div>
  </div>

  <!-- Cart Drawer -->
  <div id="cart-modal" class="fixed inset-0 z-50 hidden">
    <div onclick="toggleCart(false)" class="absolute inset-0 bg-black/40"></div>
    <div class="absolute right-0 top-0 h-full w-full max-w-md bg-white shadow-2xl flex flex-col">
      <div class="p-4 border-b flex items-center justify-between">
        <h3 class="text-lg font-extrabold">Your Cart</h3>
        <button onclick="toggleCart(false)" class="text-slate-500 font-bold text-xl px-2">&times;</button>
      </div>
      <div id="cart-items" class="flex-1 overflow-y-auto p-4 space-y-3"></div>
      <div id="cart-footer" class="p-4 border-t bg-slate-50 hidden">
        <div class="flex justify-between font-bold text-base mb-3">
          <span>Total Amount</span>
          <span id="cart-total">&#8377;0</span>
        </div>
        <button onclick="openCheckout()" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white font-bold py-3 rounded-xl">Proceed to Checkout</button>
      </div>
    </div>
  </div>

  <!-- Checkout Modal -->
  <div id="checkout-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-2 sm:p-4">
    <div onclick="closeCheckout()" class="absolute inset-0 bg-slate-950/60 backdrop-blur-[1px]"></div>
    <div class="relative bg-white w-full max-w-4xl h-[92dvh] sm:h-auto sm:max-h-[90dvh] rounded-2xl shadow-2xl z-10 flex flex-col overflow-hidden border border-slate-200">
      <div class="px-4 sm:px-6 py-3.5 bg-gradient-to-r from-[#2874f0] to-[#1d4ed8] text-white flex justify-between items-center shrink-0">
        <div class="min-w-0">
          <h3 class="text-base sm:text-lg font-extrabold tracking-tight truncate">Secure Checkout</h3>
          <p class="text-[11px] text-blue-100">eBuy.in &bull; 18% GST Tax Invoice &bull; UPI &amp; COD</p>
        </div>
        <button onclick="closeCheckout()" class="text-2xl font-bold text-white/80 hover:text-white leading-none px-1">&times;</button>
      </div>

      <form id="checkout-form" novalidate oninput="clearFieldMissingHighlight(event); autoSaveProfileFromCheckout();" onsubmit="placeOrder(event)" class="flex-1 flex flex-col min-h-0 overflow-hidden">
        <div class="flex-1 overflow-y-auto overflow-x-hidden px-4 sm:px-6 py-4 space-y-3.5 md:space-y-0 md:grid md:grid-cols-2 md:gap-5">
          <div class="space-y-3 min-w-0">
            <div class="text-xs font-extrabold uppercase tracking-wider text-slate-500">1. Delivery Details</div>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              <div>
                <label class="text-xs font-semibold text-slate-700">Customer Name *</label>
                <input required id="cust-name" type="text" placeholder="Full Name" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
              <div>
                <label class="text-xs font-semibold text-slate-700">Email (Invoice) *</label>
                <input required id="cust-email" type="email" placeholder="customer@mail.com" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
            </div>
            <div>
              <label class="text-xs font-semibold text-slate-700">Mobile Number *</label>
              <input required id="cust-phone" type="tel" pattern="[0-9]{10}" placeholder="10-digit mobile number" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
              <div>
                <label class="text-xs font-semibold text-slate-700">House Number *</label>
                <input required id="cust-house" type="text" placeholder="House / Flat no." class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
              <div>
                <label class="text-xs font-semibold text-slate-700">Street Number *</label>
                <input required id="cust-street" type="text" placeholder="Street / Lane no." class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
              <div>
                <label class="text-xs font-semibold text-slate-700">Nearby *</label>
                <input required id="cust-nearby" type="text" placeholder="Nearby / Landmark" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
            </div>
            <div>
              <label class="text-xs font-semibold text-slate-700">Full Delivery Address *</label>
              <textarea required id="cust-address" rows="2" placeholder="House no, Street, Landmark" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm break-words focus:border-[#2874f0] outline-none"></textarea>
            </div>
            <div class="grid grid-cols-2 gap-2.5">
              <div>
                <label class="text-xs font-semibold text-slate-700">City *</label>
                <input required id="cust-city" type="text" placeholder="City" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
              <div>
                <label class="text-xs font-semibold text-slate-700">Pincode *</label>
                <input required id="cust-pincode" type="text" pattern="[0-9]{6}" placeholder="6-digit PIN" class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm focus:border-[#2874f0] outline-none" />
              </div>
            </div>

            <div id="map-location-pin-card" class="bg-slate-50 border border-slate-200 rounded-2xl p-3 space-y-2">
              <div class="flex items-center justify-between gap-2 flex-wrap">
                <span class="text-xs font-bold text-slate-800">Search location</span>
                <button type="button" onclick="useCurrentGpsOnMap()" class="text-xs font-bold bg-[#2874f0] hover:bg-blue-700 text-white px-3 py-1 rounded-lg">
                  Use Current GPS
                </button>
              </div>
              <div class="flex gap-1.5">
                <input id="map-search-input" type="text" onkeydown="if(event.key==='Enter'){event.preventDefault();searchMapPlace();}" placeholder="Search place / area..." class="flex-1 min-w-0 px-3 py-1.5 bg-white border border-slate-300 rounded-xl text-xs outline-none" />
                <button type="button" onclick="searchMapPlace()" class="px-3 py-1.5 bg-slate-900 text-white rounded-xl text-xs font-bold shrink-0">Search</button>
              </div>
              <div id="google-map-canvas" class="hidden w-full h-40 rounded-xl border border-slate-300 bg-slate-200 z-0" style="display:none !important;"></div>
              <div id="picked-coords-row" class="hidden text-[11px] text-slate-600 items-center justify-between gap-2" style="display:none !important;">
                <span class="truncate">Coords: <b id="picked-coords-label">Not picked yet</b></span>
                <span id="picked-map-link-wrap" class="shrink-0"></span>
              </div>
            </div>

            <!-- Estimated Delivery Date -->
            <div class="bg-white border border-slate-200 rounded-2xl p-3 space-y-2">
              <div class="flex items-center justify-between">
                <span class="text-xs font-extrabold uppercase tracking-wider text-slate-700">Estimated Delivery</span>
                <span id="checkout-est-delivery-badge" class="text-[11px] font-extrabold text-emerald-700 bg-emerald-50 border border-emerald-200 px-2 py-0.5 rounded-full">Within 24 hrs</span>
              </div>
              <div id="checkout-items-eta-list" class="divide-y divide-slate-100 text-xs"></div>
            </div>
          </div>

          <div class="space-y-3 min-w-0">
            <div class="text-xs font-extrabold uppercase tracking-wider text-[#1d4ed8]">2. Coupons, Gift Voucher &amp; Payment</div>

            <!-- Coupons Card (100% Admin Panel / Supabase Synced) -->
            <div class="bg-white border border-slate-200 rounded-2xl p-3.5 space-y-2.5 shadow-2xs">
              <div class="flex items-center justify-between gap-2">
                <span class="text-xs font-extrabold text-slate-900">Coupons &amp; Bank Offers</span>
                <span id="coupon-sync-status-pill" class="px-2.5 py-0.5 rounded-full bg-teal-50 text-teal-800 border border-teal-200 text-[10px] font-extrabold">
                  Admin Offers
                </span>
              </div>
              <div class="flex gap-1.5">
                <input id="coupon-code-input" type="text" placeholder="Enter admin coupon code"
                  oninput="syncCouponApplyButton()"
                  onkeydown="if(event.key==='Enter'){event.preventDefault();applyCouponCode();}"
                  class="flex-1 min-w-0 px-3 py-2 border border-slate-300 rounded-full text-xs font-bold uppercase outline-none focus:border-teal-600" />
                <button type="button" onclick="applyCouponCode()" id="coupon-apply-btn"
                  class="px-4 py-2 bg-[#2874f0] hover:bg-blue-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1">
                  <span id="coupon-apply-tick" class="hidden">&#10003;</span>
                  <span id="coupon-apply-label">Apply</span>
                </button>
              </div>
              <div id="admin-coupon-chips" class="flex flex-wrap gap-2.5 pt-1"></div>
              <p id="coupon-feedback" class="text-[11px] font-semibold text-slate-600"></p>
            </div>

            <!-- Flipkart-Style Gift Voucher Redemption Card (Slide Down on Click + Optional PIN) -->
            <div id="gift-voucher-card" class="fk-voucher-card rounded-2xl p-3.5 shadow-2xs">
              <button type="button" onclick="toggleGiftVoucherPanel()" aria-expanded="false" id="gift-voucher-toggle-btn"
                class="w-full flex items-center justify-between gap-2 text-left">
                <div class="flex items-center gap-2 min-w-0">
                  <span class="px-2 py-0.5 rounded-md bg-[#2874f0] text-white text-[10px] font-extrabold uppercase tracking-wide shrink-0">Gift Card</span>
                  <span class="text-xs font-extrabold text-[#1e3a8a] truncate">Gift Voucher Redemption</span>
                </div>
                <div class="flex items-center gap-1.5 shrink-0">
                  <span id="voucher-balance-pill" class="fk-voucher-pill px-2.5 py-0.5 rounded-full text-[10px] font-extrabold">
                    eBuy Voucher
                  </span>
                  <span class="fk-voucher-chevron text-[#1e3a8a] text-xs font-extrabold leading-none">&#9662;</span>
                </div>
              </button>

              <div id="gift-voucher-body" class="fk-voucher-body space-y-2.5">
                <div class="flex gap-1.5">
                  <input id="gift-voucher-input" type="text" placeholder="Enter voucher code (e.g. EBUY250)"
                    oninput="syncGiftVoucherButton()"
                    onkeydown="if(event.key==='Enter'){event.preventDefault();redeemGiftVoucher();}"
                    class="flex-1 min-w-0 px-3 py-2 bg-white border border-blue-300 rounded-full text-xs font-bold uppercase outline-none focus:border-[#2874f0]" />
                  <button type="button" onclick="redeemGiftVoucher()" id="gift-voucher-btn"
                    class="px-4 py-2 bg-[#2874f0] hover:bg-blue-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1">
                    <span id="gift-voucher-tick" class="hidden">&#10003;</span>
                    <span id="gift-voucher-label">Redeem</span>
                  </button>
                </div>
                <div>
                  <input id="gift-voucher-pin-input" type="password" inputmode="text" placeholder="Voucher PIN / Password (if required)"
                    onkeydown="if(event.key==='Enter'){event.preventDefault();redeemGiftVoucher();}"
                    class="w-full px-3 py-2 bg-white border border-blue-200 rounded-full text-xs font-semibold outline-none focus:border-[#2874f0]" />
                </div>
                <div class="flex items-center justify-between gap-2 text-[11px]">
                  <p id="gift-voucher-feedback" class="font-semibold text-slate-600"></p>
                  <button type="button" id="gift-voucher-clear-btn" onclick="clearGiftVoucher()" class="hidden text-[10px] font-extrabold text-[#2874f0] hover:underline shrink-0">
                    Remove
                  </button>
                </div>
              </div>
            </div>

            <!-- PRICE DETAILS Breakdown -->
            <div class="bg-slate-50 border border-slate-200 rounded-2xl p-3.5 space-y-1.5 text-xs">
              <div class="text-[11px] font-extrabold uppercase tracking-wider text-slate-600 mb-1" id="price-details-heading">
                PRICE DETAILS (0 Items)
              </div>
              <div class="flex justify-between text-slate-700">
                <span>Total MRP</span>
                <span id="summary-total-mrp" class="font-bold">&#8377;0</span>
              </div>
              <div class="flex justify-between text-emerald-700">
                <span>Discount on MRP</span>
                <span id="summary-mrp-discount" class="font-bold">- &#8377;0</span>
              </div>
              <div class="flex justify-between text-emerald-700">
                <span>Coupon Discount <span id="summary-coupon-tag" class="text-[10px] font-extrabold"></span></span>
                <span id="summary-coupon-discount" class="font-bold">- &#8377;0</span>
              </div>
              <div class="flex justify-between text-[#1d4ed8]">
                <span>Gift Voucher <span id="summary-voucher-tag" class="text-[10px] font-extrabold"></span></span>
                <span id="summary-voucher-discount" class="font-bold">- &#8377;0</span>
              </div>
              <div class="flex justify-between text-slate-700">
                <span>Platform Fee</span>
                <span id="summary-platform-fee" class="font-bold">&#8377;0</span>
              </div>
              <div class="flex justify-between text-slate-700">
                <span>Handling Fee</span>
                <span id="summary-handling-fee" class="font-bold">FREE</span>
              </div>
              <div class="pt-2 mt-1 border-t border-slate-200 flex justify-between text-sm font-extrabold text-slate-900">
                <span>Total Amount</span>
                <span id="summary-total-amount" class="text-[#2874f0]">&#8377;0</span>
              </div>
            </div>

            <div id="payment-method-card" class="bg-white border-2 border-[#2874f0] ring-4 ring-[#2874f0]/15 rounded-2xl overflow-hidden shadow-md">
              <div class="p-3.5 bg-gradient-to-r from-[#eff6ff] via-[#dbeafe] to-[#eff6ff] border-b border-blue-200 space-y-2">
                <div class="flex items-center justify-between gap-2">
                  <label for="cust-payment" class="text-xs font-extrabold uppercase tracking-wide text-[#1d4ed8]">
                    Select Payment Mode *
                  </label>
                  <span id="payment-mode-indicator" class="px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-extrabold tracking-wide shadow-2xs shrink-0">
                    REQUIRED
                  </span>
                </div>
                <select id="cust-payment" onchange="clearFieldMissingHighlight({ target: this }); toggleUpiBox();"
                  class="w-full px-3.5 py-2.5 border-2 border-[#2874f0]/75 rounded-xl text-sm bg-white font-extrabold text-slate-900 shadow-2xs focus:border-[#1d4ed8] focus:ring-2 focus:ring-[#2874f0]/25 outline-none transition">
                  <option value="">-- Choose Payment Mode (UPI / COD) --</option>
                  <option value="UPI">1. UPI Payment (Recommended - Instant Pay)</option>
                  <option value="COD">2. Cash on Delivery (COD)</option>
                </select>
                <p id="payment-mode-hint" class="hidden text-[11px] font-bold text-amber-700" style="display:none !important;"></p>
              </div>

              <div id="upi-box" class="hidden bg-gradient-to-br from-blue-50/70 to-indigo-50/60 p-3.5 space-y-3 text-xs border-t-4 border-t-[#2874f0]">
                <div class="flex items-start justify-between gap-3">
                  <div class="min-w-0">
                    <div class="text-[10px] font-bold uppercase tracking-wider text-[#2874f0]">Amount Payable</div>
                    <div id="upi-pay-amount" class="text-xl font-extrabold text-slate-900 leading-tight mt-0.5">&#8377;0</div>
                  </div>
                  <span class="px-2.5 py-1 rounded-full bg-amber-100 text-amber-800 font-extrabold text-[10px] shrink-0" id="upi-status-badge">Pending</span>
                </div>

                <div id="merchant-upi-card" class="hidden bg-white border border-blue-200 rounded-xl px-3 py-2 flex items-center justify-between gap-2" style="display:none !important;">
                  <div class="min-w-0">
                    <div class="text-[10px] font-semibold text-slate-500">Merchant UPI ID</div>
                    <div id="store-upi-display" class="font-extrabold text-slate-900 truncate select-all"></div>
                  </div>
                  <button type="button" onclick="copyUpiId()" class="px-2.5 py-1 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-800 font-bold text-[11px] shrink-0">
                    Copy
                  </button>
                </div>

                <div class="hidden" style="display:none !important;">
                  <a id="upi-intent-link" href="#" onclick="handleUpiPlaceOrder(event)" class="w-full inline-flex items-center justify-center bg-[#2874f0] hover:bg-blue-700 text-white text-xs font-extrabold py-2.5 px-4 rounded-xl shadow-xs transition-colors">
                    Pay via UPI App &amp; Place Order
                  </a>
                </div>

                <div id="upi-utr-section" class="hidden pt-1 border-t border-blue-200/70 space-y-1.5" style="display:none !important;">
                  <label class="font-semibold text-slate-700 block">UPI UTR / Transaction Ref (Verification Required for UPI)</label>
                  <div class="flex gap-2">
                    <input id="upi-ref-input" type="text" inputmode="numeric" maxlength="12" oninput="onUpiRefInput()" placeholder="Enter 12-digit UPI UTR" class="flex-1 min-w-0 px-3 py-2 bg-white border border-slate-300 rounded-xl text-xs outline-none focus:border-[#2874f0]" />
                    <button type="button" onclick="checkUpiPaymentStatus()" class="px-3.5 py-2 bg-slate-900 hover:bg-slate-800 text-white font-bold rounded-xl text-xs shrink-0">
                      Verify
                    </button>
                  </div>
                  <p id="upi-guard-msg" class="hidden text-[11px] font-semibold text-amber-800" style="display:none !important;"></p>
                </div>
              </div>
            </div>

            <div class="bg-emerald-50/70 border border-emerald-200 rounded-2xl p-3 text-[11px] text-emerald-950 flex items-center justify-between gap-2">
              <span class="font-semibold">GSTIN: <b id="checkout-gstin-label">07AABCE1234F1Z5</b></span>
              <span class="font-extrabold text-emerald-700">18% GST Included</span>
            </div>
          </div>
        </div>

        <div class="px-4 sm:px-6 py-3 border-t border-slate-200 bg-white shrink-0">
          <button id="place-order-btn" type="submit" class="w-full bg-[#2874f0] hover:bg-blue-700 disabled:bg-slate-400 disabled:cursor-not-allowed text-white font-extrabold py-3 rounded-xl shadow-md transition-colors">
            Select Payment Mode to Continue
          </button>
        </div>
      </form>
    </div>
  </div>

  <!-- UPI Payment Confirmation / Auto-Cancel Modal -->
  <div id="upi-confirm-modal" class="fixed inset-0 z-[60] hidden flex items-center justify-center p-3 sm:p-4">
    <div class="absolute inset-0 bg-slate-950/65 backdrop-blur-[1px]"></div>
    <div class="relative bg-white w-full max-w-sm rounded-2xl p-5 shadow-2xl z-10 space-y-3 border border-blue-200">
      <div class="flex items-center justify-between">
        <span class="px-2.5 py-0.5 rounded-full bg-blue-100 text-[#1d4ed8] text-[10px] font-extrabold uppercase">UPI Payment Status</span>
        <span id="upi-confirm-timer" class="text-xs font-extrabold text-rose-600">03:00</span>
      </div>
      <h3 class="text-base font-extrabold text-slate-900">Has your UPI payment been completed?</h3>
      <p class="text-xs text-slate-600 leading-relaxed">
        Order <strong id="upi-confirm-order-no" class="text-[#2874f0]"></strong> (<strong id="upi-confirm-amount"></strong>). Your order will be confirmed once payment succeeds; if unpaid, it will be auto-cancelled.
      </p>
      <div class="grid grid-cols-2 gap-2 pt-1">
        <button type="button" onclick="confirmPendingUpiOrder()" class="bg-[#2874f0] hover:bg-blue-700 text-white font-extrabold py-2.5 rounded-xl text-xs">
          Payment Successful
        </button>
        <button type="button" onclick="cancelPendingUpiOrder('Payment not completed')" class="bg-red-600 hover:bg-red-700 text-white font-extrabold py-2.5 rounded-xl text-xs">
          Not Paid / Cancel
        </button>
      </div>
    </div>
  </div>

  <!-- Orders Modal -->
  <div id="orders-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-3 sm:p-4">
    <div onclick="closeOrdersModal()" class="absolute inset-0 bg-black/50"></div>
    <div class="relative bg-white w-full max-w-2xl rounded-2xl p-5 sm:p-6 shadow-xl z-10 max-h-[88dvh] overflow-y-auto">
      <div class="flex justify-between items-center mb-3">
        <h3 id="orders-modal-title" class="text-xl font-extrabold">My Orders &amp; Tracking</h3>
        <div class="flex items-center gap-2">
          <button onclick="closeOrdersModal();openAuthModal();" class="hidden text-xs font-bold text-[#2874f0] underline">OTP Login</button>
          <button onclick="closeOrdersModal()" class="text-xl font-bold text-slate-400">&times;</button>
        </div>
      </div>
      <div class="flex gap-2 mb-4">
        <input id="modal-track-input" type="text" placeholder="Search Order No (e.g. EBUY-849201)" class="w-full px-3 py-2 border rounded-xl text-xs" />
        <button onclick="trackOrderFromModal()" class="bg-slate-900 text-white text-xs font-bold px-4 rounded-xl">Track</button>
      </div>
      <div id="orders-modal-body" class="space-y-4"></div>
    </div>
  </div>

  <!-- Cancel Order Reason Modal -->
  <div id="cancel-reason-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-3 sm:p-4">
    <div onclick="closeCancelReasonModal()" class="absolute inset-0 bg-black/50"></div>
    <div class="relative bg-white w-full max-w-sm rounded-2xl p-5 shadow-xl z-10 space-y-3">
      <div class="flex justify-between items-center">
        <h3 class="text-base font-extrabold text-slate-900">Cancel Order</h3>
        <button type="button" onclick="closeCancelReasonModal()" class="text-xl font-bold text-slate-400">&times;</button>
      </div>
      <p class="text-xs text-slate-600">
        Please enter a reason to cancel order <strong id="cancel-order-number-label" class="text-[#2874f0]"></strong>.
      </p>
      <div>
        <label for="cancel-reason-input" class="text-xs font-bold text-slate-700">Customer Reason *</label>
        <textarea id="cancel-reason-input" rows="3" placeholder="Enter your reason..."
          oninput="syncCancelReasonState()"
          class="w-full mt-1 px-3 py-2 border border-slate-300 rounded-xl text-sm outline-none focus:border-red-600"></textarea>
        <p id="cancel-reason-error" class="text-[11px] font-semibold text-red-600 mt-1">An order cannot be cancelled without a reason (min 3 characters).</p>
      </div>
      <div class="flex gap-2 pt-1">
        <button type="button" onclick="closeCancelReasonModal()" class="flex-1 bg-slate-100 hover:bg-slate-200 text-slate-800 font-bold py-2.5 rounded-xl text-xs">
          Keep Order
        </button>
        <button id="confirm-cancel-order-btn" type="button" disabled onclick="submitOrderCancellation()"
          class="flex-1 bg-red-600 hover:bg-red-700 disabled:bg-slate-300 disabled:cursor-not-allowed text-white font-bold py-2.5 rounded-xl text-xs">
          Confirm Cancel
        </button>
      </div>
    </div>
  </div>

  <!-- eBuy.in Smart Original Invoice Modal -->
  <div id="invoice-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-2.5 sm:p-4">
    <div onclick="continueToShopping()" class="absolute inset-0 bg-slate-950/65 backdrop-blur-[1px]"></div>
    <div class="relative bg-white w-full max-w-md max-h-[94dvh] rounded-2xl overflow-hidden shadow-2xl z-10 flex flex-col border border-blue-200">
      <div class="bg-gradient-to-r from-[#2874f0] via-[#3b82f6] to-[#1d4ed8] text-white px-4 py-2.5 flex justify-between items-center shrink-0">
        <div class="flex items-center gap-2 min-w-0">
          <span id="invoice-doc-badge" class="bg-[#ffe500] text-slate-950 text-[10px] font-extrabold px-2 py-0.5 rounded-full shrink-0">TAX INVOICE</span>
          <span class="text-xs font-extrabold tracking-wide truncate">eBuy.in</span>
        </div>
        <div class="flex items-center gap-1.5 shrink-0">
          <button type="button" onclick="openOrderInTracker()" class="hidden px-2 py-0.5 rounded-md bg-[#ffe500] text-slate-950 text-[10px] font-extrabold">Track</button>
          <button type="button" onclick="printInvoiceModal()" class="px-2 py-0.5 rounded-md bg-white/15 hover:bg-white/25 text-[10px] font-extrabold">Print</button>
          <button type="button" onclick="shareInvoiceSummary()" class="px-2 py-0.5 rounded-md bg-white/15 hover:bg-white/25 text-[10px] font-extrabold">Share</button>
          <button onclick="continueToShopping()" class="text-xl font-bold text-white/90 hover:text-white leading-none px-1">&times;</button>
        </div>
      </div>
      <div class="p-2.5 sm:p-3 flex-1 min-h-0 flex flex-col gap-2.5 overflow-y-auto bg-slate-50/60">
        <div id="invoice-printable-area" class="border border-blue-100 rounded-xl overflow-hidden bg-white text-[11px] leading-tight shadow-xs shrink-0"></div>
        <div class="shrink-0 pt-0.5">
          <button onclick="continueToShopping()" class="w-full bg-[#ffe500] hover:bg-amber-300 active:scale-[0.99] text-slate-950 rounded-xl font-extrabold py-3.5 px-5 text-sm shadow-md border border-yellow-400 transition">
            Continue Shopping
          </button>
        </div>
      </div>
    </div>
  </div>

  <!-- Discount Deals Page Modal -->
  <div id="discount-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-2 sm:p-4">
    <div onclick="closeDiscountPage()" class="absolute inset-0 bg-slate-950/60 backdrop-blur-[1px]"></div>
    <div class="relative bg-slate-50 w-full max-w-5xl h-[92dvh] rounded-2xl shadow-2xl z-10 flex flex-col overflow-hidden border border-red-200">
      <div class="px-4 sm:px-6 py-3.5 bg-gradient-to-r from-[#b91c1c] via-[#dc2626] to-[#ef4444] text-white flex justify-between items-center shrink-0">
        <div class="min-w-0">
          <div class="flex items-center gap-2">
            <span class="bg-[#ffe500] text-slate-950 text-[10px] font-extrabold px-2 py-0.5 rounded-full">UP TO 80% OFF</span>
            <h3 class="text-base sm:text-lg font-extrabold truncate">Best Discount Deals</h3>
          </div>
          <p id="discount-count-label" class="text-[11px] text-red-100 mt-0.5">Loading deals...</p>
        </div>
        <button onclick="closeDiscountPage()" class="text-2xl font-bold text-white/90 hover:text-white leading-none px-1">&times;</button>
      </div>

      <div class="bg-white border-b border-slate-200 px-3 sm:px-5 py-2.5 flex gap-2 overflow-x-auto no-scrollbar shrink-0">
        <button onclick="renderDiscountProducts(1)" data-disc-min="1" class="disc-chip px-3 py-1 rounded-full text-xs font-extrabold bg-[#dc2626] text-white whitespace-nowrap">All Deals</button>
        <button onclick="renderDiscountProducts(20)" data-disc-min="20" class="disc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">20%+ OFF</button>
        <button onclick="renderDiscountProducts(50)" data-disc-min="50" class="disc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">50%+ OFF</button>
        <button onclick="renderDiscountProducts(70)" data-disc-min="70" class="disc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">70%+ OFF</button>
      </div>

      <div class="flex-1 overflow-y-auto p-3 sm:p-5">
        <div id="discount-products-grid" class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3"></div>
      </div>
    </div>
  </div>

  <!-- Mobile Accessories Modal -->
  <div id="mobile-accessories-modal" class="fixed inset-0 z-50 hidden flex items-center justify-center p-2 sm:p-4">
    <div onclick="closeMobileAccessoriesPage()" class="absolute inset-0 bg-slate-950/60 backdrop-blur-[1px]"></div>
    <div class="relative bg-slate-50 w-full max-w-5xl h-[92dvh] rounded-2xl shadow-2xl z-10 flex flex-col overflow-hidden border border-blue-200">
      <div class="px-4 sm:px-6 py-3.5 bg-gradient-to-r from-slate-950 via-[#1d4ed8] to-[#2874f0] text-white flex justify-between items-center shrink-0">
        <div class="min-w-0">
          <div class="flex items-center gap-2">
            <span class="bg-[#ffe500] text-slate-950 text-[10px] font-extrabold px-2 py-0.5 rounded-full">NEW LAUNCH</span>
            <h3 class="text-base sm:text-lg font-extrabold truncate">Mobile Accessories</h3>
          </div>
          <p id="mobile-acc-count-label" class="text-[11px] text-blue-100 mt-0.5">Loading accessories...</p>
        </div>
        <button onclick="closeMobileAccessoriesPage()" class="text-2xl font-bold text-white/90 hover:text-white leading-none px-1">&times;</button>
      </div>

      <div class="bg-white border-b border-slate-200 px-3 sm:px-5 py-2.5 flex gap-2 overflow-x-auto no-scrollbar shrink-0">
        <button onclick="renderMobileAccessories('all')" data-acc-filter="all" class="acc-chip px-3 py-1 rounded-full text-xs font-extrabold bg-[#2874f0] text-white whitespace-nowrap">All Accessories</button>
        <button onclick="renderMobileAccessories('charger')" data-acc-filter="charger" class="acc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">Chargers &amp; Cables</button>
        <button onclick="renderMobileAccessories('audio')" data-acc-filter="audio" class="acc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">Earbuds &amp; Audio</button>
        <button onclick="renderMobileAccessories('case')" data-acc-filter="case" class="acc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap">Cases &amp; Powerbanks</button>
      </div>

      <div class="flex-1 overflow-y-auto p-3 sm:p-5">
        <div id="mobile-accessories-grid" class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3"></div>
      </div>
    </div>
  </div>

  <script>
    const ADMIN_INVOICE_EMAIL = "ebuysupportindia@gmail.com";
    const SUPABASE_FALLBACK_URL = "https://hedhbrgajkbdbqwazzuc.supabase.co";
    const SUPABASE_FALLBACK_KEY = "sb_publishable_16anTkJH__E7qoSqbBlCAQ_t_Jcm1C_";
    const FALLBACK_IMG = "https://placehold.co/400x400/f1f5f9/475569?text=eBuy";
    const REVIEWS_STORAGE_KEY = "ebuy_order_reviews";
    const ADMIN_CUSTOMER_REVIEWS_KEY = "ebuy_customer_reviews_v1";
    const ADMIN_CATALOG_META_KEY = "ebuy_catalog_meta_v1";
    const HEAVY_DEAL_ALERT_KEY = "ebuy_heavy_deal_alert_v1";
    const PRODUCTS_CACHE_KEY = "ebuy_products_cache_v1";
    const PRODUCTS_CACHE_TTL_MS = 3 * 60 * 1000;
    const COUPON_USAGE_STORAGE_KEY = "ebuy_coupon_usage_v1";
    const STORE_COUPONS_KEY = "ebuy_store_coupons_v1";
    const STORE_FEES_KEY = "ebuy_store_fees_v1";
    const SVG_STROKE = `stroke="#0f172a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"`;
    const CATEGORY_ICONS = {
      All: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="8" y="11" width="20" height="18" rx="3.5" ${SVG_STROKE}/><path d="M12.5 14.5C13.5 18 22.5 18 23.5 14.5" fill="#ffe500" stroke="#0f172a" stroke-width="1.8" stroke-linecap="round"/><path d="M14.5 11V8.5a3.5 3.5 0 0 1 7 0V11" ${SVG_STROKE}/></svg>`,
      Fashion: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M13 8l5 2.5L23 8l5.5 3.8-2.3 5.2-2.7-1.4V28H12.7V15.6l-2.7 1.4-2.3-5.2L13 8z" ${SVG_STROKE}/><rect x="13" y="24.5" width="10" height="3.5" rx="1" fill="#ffe500"/></svg>`,
      Men: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M13 8l5 2.5L23 8l5.5 3.8-2.3 5.2-2.7-1.4V28H12.7V15.6l-2.7 1.4-2.3-5.2L13 8z" ${SVG_STROKE}/><rect x="13" y="24.5" width="10" height="3.5" rx="1" fill="#ffe500"/></svg>`,
      Women: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M13 8l5 2.5L23 8l5.5 3.8-2.3 5.2-2.7-1.4V28H12.7V15.6l-2.7 1.4-2.3-5.2L13 8z" ${SVG_STROKE}/><rect x="13" y="24.5" width="10" height="3.5" rx="1" fill="#ffe500"/></svg>`,
      Mobiles: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="11.5" y="6.5" width="13" height="23" rx="2.6" ${SVG_STROKE}/><path d="M12.2 24.5h11.6v2.4a2 2 0 0 1-2 2h-7.6a2 2 0 0 1-2-2v-2.4z" fill="#ffe500"/><circle cx="18" cy="27" r="1" fill="#0f172a"/></svg>`,
      Mobile: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="11.5" y="6.5" width="13" height="23" rx="2.6" ${SVG_STROKE}/><path d="M12.2 24.5h11.6v2.4a2 2 0 0 1-2 2h-7.6a2 2 0 0 1-2-2v-2.4z" fill="#ffe500"/><circle cx="18" cy="27" r="1" fill="#0f172a"/></svg>`,
      Electronics: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="8.5" y="9" width="19" height="13.5" rx="2" ${SVG_STROKE}/><path d="M6 25.5h24l-1.5-3H7.5L6 25.5z" fill="#ffe500" ${SVG_STROKE}/></svg>`,
      "Mobile Accessories": `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="12.5" y="13" width="11" height="12.5" rx="2.2" ${SVG_STROKE}/><path d="M15.5 13V8.5M20.5 13V8.5" ${SVG_STROKE}/><path d="M18 16.5l-1.8 2.8h2l-.3 2.7 2.2-3.2h-1.9l.2-2.3z" fill="#ffe500"/></svg>`,
      Beauty: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="14.5" y="19.5" width="7" height="9.5" rx="1.5" ${SVG_STROKE}/><path d="M16 19.5v-5.5l4-3v8.5" fill="#ffe500" ${SVG_STROKE}/></svg>`,
      Home: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M11.5 21.5L14 10h8l2.5 11.5h-13z" ${SVG_STROKE}/><path d="M13 15.5h10l1.5 6h-13l1.5-6z" fill="#ffe500"/><path d="M18 21.5V28M14 28h8" ${SVG_STROKE}/></svg>`,
      Appliances: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="6.5" y="8.5" width="23" height="16.5" rx="2" ${SVG_STROKE}/><path d="M7.2 20.5h21.6v2.5a1.5 1.5 0 0 1-1.5 1.5H8.7a1.5 1.5 0 0 1-1.5-1.5v-2.5z" fill="#ffe500"/><path d="M13 28.5h10" ${SVG_STROKE}/></svg>`,
      Shoes: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M7 22l5-7.5 5 3.8 7 2 4.5 3.2V27H7v-5z" ${SVG_STROKE}/><rect x="7.5" y="24.5" width="20.5" height="2.2" fill="#ffe500"/></svg>`,
      Accessories: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="10" y="14.5" width="16" height="13.5" rx="2.5" ${SVG_STROKE}/><path d="M14 14.5v-3a4 4 0 0 1 8 0v3" ${SVG_STROKE}/><rect x="10.8" y="23.5" width="14.4" height="3.8" rx="1" fill="#ffe500"/></svg>`,
      Watches: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M14.5 6.5h7v4h-7zM14.5 25.5h7v4h-7z" ${SVG_STROKE}/><circle cx="18" cy="18" r="7.5" fill="#ffe500" ${SVG_STROKE}/><path d="M18 14.5v3.8l2.5 1.7" ${SVG_STROKE}/></svg>`,
      Grocery: `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><path d="M7.5 11h3.8l2.2 11.5h11.5l2-7.5H13" ${SVG_STROKE}/><circle cx="15.5" cy="27.5" r="2" fill="#ffe500" ${SVG_STROKE}/><circle cx="24" cy="27.5" r="2" fill="#ffe500" ${SVG_STROKE}/></svg>`
    };
    const DEFAULT_CATEGORY_ICON = `<svg viewBox="0 0 36 36" class="w-7 h-7" fill="none"><rect x="8.5" y="11" width="19" height="17" rx="2.5" ${SVG_STROKE}/><rect x="9.2" y="23.5" width="17.6" height="3.8" rx="1" fill="#ffe500"/><path d="M14 11V9a4 4 0 0 1 8 0v2" ${SVG_STROKE}/></svg>`;

    const FALLBACK_STORE_FEES = {
      platform_fee: 23,
      handling_fee: 0,
      delivery_fee: 0,
      free_delivery_above: 499,
      cod_fee: 0,
      gst_rate: 18,
      show_zero_as_free: true
    };

    let syncedStoreCoupons = [];
    let syncedStoreFees = { ...FALLBACK_STORE_FEES };

    let db = null;
    let currentUser = null;
    let savedCustomer = JSON.parse(localStorage.getItem("ebuy_customer_profile") || "null");
    let orderReviewsMap = JSON.parse(localStorage.getItem(REVIEWS_STORAGE_KEY) || "{}");
    let allProducts = [];
    let selectedCategory = "All";
    let cart = JSON.parse(localStorage.getItem("ebuy_cart") || "[]");
    let upiVerifiedPaid = false;
    let verifiedUpiRef = "";
    let deferredInstallPrompt = null;
    let cachedOrdersList = [];
    let pickedLatLng = null;
    let currentExactLocation = "";
    let pendingOtpEmail = "";
    let pendingOtpMeta = { name: "", phone: "" };
    let otpCooldownTimer = null;
    let pendingCancelOrderNumber = "";
    let pendingUpiOrder = null;
    let upiWatchTimer = null;
    let upiCountdownInterval = null;
    let toastTimers = [];
    let successPopupTimer = null;
    let promoHideTimer = null;
    let hasPromoDigest = false;
    let promoTouchStartY = 0;
    let ordersRequestSeq = 0;
    let activeInvoiceOrder = null;

    let appliedCoupon = null;
    let appliedGiftVoucher = null;
    let couponUsageMap = readJsonSafe(COUPON_USAGE_STORAGE_KEY, {});

    function clearFieldMissingHighlight(e) {
      const target = e?.target;
      if (!target) return;
      target.classList.remove("field-missing-focus", "ring-2", "ring-rose-400", "ring-amber-400");
    }

    function focusMissingCheckoutField(el) {
      if (!el) return;
      const form = document.getElementById("checkout-form");
      form?.querySelectorAll(".field-missing-focus").forEach(n => n.classList.remove("field-missing-focus"));
      el.classList.add("field-missing-focus");
      el.scrollIntoView({ behavior: "smooth", block: "center" });
      try {
        el.focus({ preventScroll: true });
      } catch (_e) {
        el.focus();
      }
    }

    function normalizeAdminCoupon(raw) {
      if (!raw || typeof raw !== "object") return null;
      const code = String(raw.code || raw.coupon_code || raw.name || "").trim().toUpperCase();
      if (!code) return null;
      const isActive = raw.active !== false && raw.is_active !== false && String(raw.status || "active").toLowerCase() !== "inactive";
      if (!isActive) return null;

      const rawType = String(raw.type || raw.discount_type || "flat").toLowerCase();
      const type = rawType.includes("pct") || rawType.includes("percent") ? "percent" : "flat";
      const value = Number(raw.value ?? raw.discount_value ?? raw.amount ?? raw.discount ?? 0) || 0;
      const minOrder = Number(raw.min_order ?? raw.min_subtotal ?? raw.min_cart ?? 0) || 0;
      const maxDiscount = Number(raw.max_discount ?? raw.max_cap ?? (type === "flat" ? value : 0)) || 0;
      const firstOrderOnly = Boolean(raw.first_order_only ?? raw.firstOrderOnly ?? false);
      const maxUsesPerUser = Number(raw.max_uses_per_user ?? raw.per_user_limit ?? (firstOrderOnly ? 1 : 0)) || 0;

      const defaultSub = type === "percent"
        ? `${value}% off${minOrder > 0 ? ` • Min ₹${minOrder}` : ""}`
        : `₹${value} off${minOrder > 0 ? ` • Min ₹${minOrder}` : firstOrderOnly ? " • 1st order only" : ""}`;

      return {
        code,
        type,
        value,
        min_order: minOrder,
        max_discount: maxDiscount,
        first_order_only: firstOrderOnly,
        max_uses_per_user: maxUsesPerUser,
        subtitle: String(raw.subtitle || raw.description || defaultSub).trim(),
        active: true
      };
    }

    function extractCouponsFromPayload(raw) {
      if (!raw) return [];
      if (Array.isArray(raw)) return raw;
      if (typeof raw === "string") {
        try { return extractCouponsFromPayload(JSON.parse(raw)); } catch (_e) { return []; }
      }
      if (typeof raw === "object") {
        if (Array.isArray(raw.coupons)) return raw.coupons;
        if (Array.isArray(raw.items)) return raw.items;
        return Object.entries(raw).map(([k, v]) => (typeof v === "object" ? { code: k, ...v } : null)).filter(Boolean);
      }
      return [];
    }

    async function loadSyncedStoreCouponsAndFees(dbClient) {
      let coupons = [];
      let fees = { ...FALLBACK_STORE_FEES };

      try {
        const rawC = localStorage.getItem(STORE_COUPONS_KEY);
        if (rawC) {
          coupons = extractCouponsFromPayload(rawC).map(normalizeAdminCoupon).filter(Boolean);
        }
      } catch (_e) {}

      try {
        const rawF = localStorage.getItem(STORE_FEES_KEY);
        if (rawF) fees = { ...fees, ...(JSON.parse(rawF) || {}) };
      } catch (_e) {}

      if (dbClient) {
        try {
          const [{ data: cData }, { data: fData }] = await Promise.all([
            dbClient.from("coupons").select("*").eq("active", true),
            dbClient.from("store_settings").select("*").eq("key", "checkout_fees").maybeSingle()
          ]);
          if (Array.isArray(cData)) {
            const dbCoupons = cData.map(normalizeAdminCoupon).filter(Boolean);
            if (dbCoupons.length) {
              coupons = dbCoupons;
              localStorage.setItem(STORE_COUPONS_KEY, JSON.stringify(dbCoupons));
            }
          }
          if (fData?.value && typeof fData.value === "object") {
            fees = { ...fees, ...fData.value };
            localStorage.setItem(STORE_FEES_KEY, JSON.stringify(fees));
          }
        } catch (_e) {}
      }

      syncedStoreCoupons = coupons;
      syncedStoreFees = { ...FALLBACK_STORE_FEES, ...(fees || {}) };
      return { coupons: syncedStoreCoupons, fees: syncedStoreFees };
    }

    function getSyncedCouponRule(code) {
      const target = String(code || "").trim().toUpperCase();
      return (syncedStoreCoupons || []).find(c => String(c?.code || "").trim().toUpperCase() === target) || null;
    }

    function getUserCouponKey(emailOverride, phoneOverride) {
      const email = String(
        emailOverride ||
        document.getElementById("cust-email")?.value ||
        currentUser?.email ||
        savedCustomer?.email ||
        ""
      ).trim().toLowerCase();
      if (email) return `email:${email}`;
      const phone = String(
        phoneOverride ||
        document.getElementById("cust-phone")?.value ||
        savedCustomer?.phone ||
        ""
      ).replace(/\D/g, "");
      if (phone) return `phone:${phone}`;
      return "guest:default";
    }

    function getCouponUsageCount(code, emailOverride, phoneOverride) {
      const c = String(code || "").trim().toUpperCase();
      if (!c) return 0;
      const key = getUserCouponKey(emailOverride, phoneOverride);
      const countByKey = Number(couponUsageMap?.[c]?.[key] || 0);
      const guestCount = Number(couponUsageMap?.[c]?.["guest:default"] || 0);
      return Math.max(countByKey, key === "guest:default" ? guestCount : 0);
    }

    function markCouponUsed(code, emailOverride, phoneOverride) {
      const c = String(code || "").trim().toUpperCase();
      if (!c) return;
      const key = getUserCouponKey(emailOverride, phoneOverride);
      couponUsageMap[c] = couponUsageMap[c] || {};
      couponUsageMap[c][key] = Number(couponUsageMap[c][key] || 0) + 1;
      couponUsageMap[c]["guest:default"] = Number(couponUsageMap[c]["guest:default"] || 0) + 1;
      localStorage.setItem(COUPON_USAGE_STORAGE_KEY, JSON.stringify(couponUsageMap));
    }

    function calculateSyncedCouponDiscount(coupon, subtotal, usageCount = 0) {
      if (!coupon || coupon.active === false) return { valid: false, discount: 0, reason: "Invalid coupon" };
      if (coupon.first_order_only && usageCount > 0) return { valid: false, discount: 0, reason: "Already used • 1st order only" };
      if (coupon.max_uses_per_user > 0 && usageCount >= coupon.max_uses_per_user) {
        return { valid: false, discount: 0, reason: "Usage limit reached" };
      }
      const minOrder = Number(coupon.min_order || 0);
      if (subtotal < minOrder) return { valid: false, discount: 0, reason: `Min ₹${minOrder}` };

      let discount = coupon.type === "percent"
        ? (subtotal * Number(coupon.value || 0)) / 100
        : Number(coupon.value || 0);

      const cap = Number(coupon.max_discount || 0);
      if (cap > 0) discount = Math.min(discount, cap);
      discount = Math.max(0, Math.min(subtotal, Math.round(discount)));
      return { valid: true, discount, reason: "" };
    }

    function hashPinSync(pin) {
      const s = String(pin || "").trim();
      let h = 2166136261;
      for (let i = 0; i < s.length; i++) {
        h ^= s.charCodeAt(i);
        h = Math.imul(h, 16777619);
      }
      return "fnv1a_" + (h >>> 0).toString(16).padStart(8, "0");
    }

    function toggleGiftVoucherPanel(forceOpen) {
      const card = document.getElementById("gift-voucher-card");
      const btn = document.getElementById("gift-voucher-toggle-btn");
      if (!card) return;
      const shouldOpen = typeof forceOpen === "boolean"
        ? forceOpen
        : !card.classList.contains("is-open");
      card.classList.toggle("is-open", shouldOpen);
      if (btn) btn.setAttribute("aria-expanded", String(shouldOpen));
    }

    function syncGiftVoucherButton() {
      const btn = document.getElementById("gift-voucher-btn");
      const tick = document.getElementById("gift-voucher-tick");
      const label = document.getElementById("gift-voucher-label");
      const clearBtn = document.getElementById("gift-voucher-clear-btn");
      const val = String(document.getElementById("gift-voucher-input")?.value || "").trim().toUpperCase();
      const isApplied = Boolean(appliedGiftVoucher && val === appliedGiftVoucher.code);

      if (tick) tick.classList.toggle("hidden", !isApplied);
      if (label) label.textContent = isApplied ? "Applied" : "Redeem";
      if (clearBtn) clearBtn.classList.toggle("hidden", !appliedGiftVoucher);
      if (btn) {
        btn.className = isApplied
          ? "px-4 py-2 bg-emerald-600 hover:bg-emerald-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1"
          : "px-4 py-2 bg-[#2874f0] hover:bg-blue-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1";
      }
    }

    function clearGiftVoucher() {
      appliedGiftVoucher = null;
      const input = document.getElementById("gift-voucher-input");
      if (input) input.value = "";
      const pinInput = document.getElementById("gift-voucher-pin-input");
      if (pinInput) pinInput.value = "";
      const pill = document.getElementById("voucher-balance-pill");
      if (pill) pill.textContent = "eBuy Voucher";
      const fb = document.getElementById("gift-voucher-feedback");
      if (fb) { fb.textContent = "Gift voucher removed."; fb.className = "font-semibold text-slate-600"; }
      syncGiftVoucherButton();
      refreshCheckoutPriceSummary();
    }

    async function redeemGiftVoucher() {
      toggleGiftVoucherPanel(true);
      const input = document.getElementById("gift-voucher-input");
      const pinInput = document.getElementById("gift-voucher-pin-input");
      const fb = document.getElementById("gift-voucher-feedback");
      const pill = document.getElementById("voucher-balance-pill");
      const code = String(input?.value || "").trim().toUpperCase();
      const enteredPin = String(pinInput?.value || "").trim();

      if (!code) {
        clearGiftVoucher();
        return;
      }
      if (!db) {
        if (fb) { fb.textContent = "Database not ready."; fb.className = "font-bold text-rose-600"; }
        return;
      }

      const btn = document.getElementById("gift-voucher-btn");
      if (btn) { btn.disabled = true; }
      if (fb) { fb.textContent = "Checking voucher..."; fb.className = "font-semibold text-[#1d4ed8]"; }

      try {
        const { data, error } = await db
          .from("gift_vouchers")
          .select("*")
          .eq("code", code)
          .maybeSingle();

        if (error) throw error;
        if (!data) {
          appliedGiftVoucher = null;
          if (fb) { fb.textContent = `Invalid gift voucher "${code}".`; fb.className = "font-bold text-rose-600"; }
          syncGiftVoucherButton();
          refreshCheckoutPriceSummary();
          return;
        }
        if (data.is_active === false) {
          appliedGiftVoucher = null;
          if (fb) { fb.textContent = "This gift voucher is inactive."; fb.className = "font-bold text-rose-600"; }
          syncGiftVoucherButton();
          refreshCheckoutPriceSummary();
          return;
        }
        if (data.expires_at && new Date(data.expires_at).getTime() < Date.now()) {
          appliedGiftVoucher = null;
          if (fb) { fb.textContent = "This gift voucher has expired."; fb.className = "font-bold text-rose-600"; }
          syncGiftVoucherButton();
          refreshCheckoutPriceSummary();
          return;
        }

        const storedHash = String(data.pin_hash || "").trim();
        const requiresPin = Boolean(data.has_pin || storedHash);
        if (requiresPin) {
          if (!enteredPin) {
            appliedGiftVoucher = null;
            if (fb) { fb.textContent = "Please enter the Voucher PIN / Password."; fb.className = "font-bold text-rose-600"; }
            pinInput?.focus();
            syncGiftVoucherButton();
            refreshCheckoutPriceSummary();
            return;
          }
          if (storedHash && hashPinSync(enteredPin) !== storedHash) {
            appliedGiftVoucher = null;
            if (fb) { fb.textContent = "Incorrect Voucher PIN / Password."; fb.className = "font-bold text-rose-600"; }
            syncGiftVoucherButton();
            refreshCheckoutPriceSummary();
            return;
          }
        }

        const remaining = Number(data.remaining_balance || 0);
        if (remaining <= 0) {
          appliedGiftVoucher = null;
          if (fb) { fb.textContent = "Voucher balance is ₹0 (already redeemed)."; fb.className = "font-bold text-rose-600"; }
          syncGiftVoucherButton();
          refreshCheckoutPriceSummary();
          return;
        }

        appliedGiftVoucher = {
          code: String(data.code || code).toUpperCase(),
          remainingBalance: remaining,
          amountUsed: 0,
          expiresAt: data.expires_at || null
        };
        if (pill) pill.textContent = `Bal ₹${remaining.toLocaleString("en-IN")}`;
        syncGiftVoucherButton();
        refreshCheckoutPriceSummary();
        if (fb) {
          fb.textContent = `✓ ${appliedGiftVoucher.code} applied (₹${appliedGiftVoucher.amountUsed.toLocaleString("en-IN")} used, ₹${Math.max(0, remaining - appliedGiftVoucher.amountUsed).toLocaleString("en-IN")} left).`;
          fb.className = "font-bold text-[#1d4ed8]";
        }
      } catch (e) {
        appliedGiftVoucher = null;
        if (fb) {
          fb.textContent = e?.message || "Could not verify gift voucher (check Supabase RLS).";
          fb.className = "font-bold text-rose-600";
        }
        syncGiftVoucherButton();
        refreshCheckoutPriceSummary();
      } finally {
        if (btn) btn.disabled = false;
      }
    }

    async function persistGiftVoucherRedemption(orderNumber, voucherObj) {
      if (!db || !voucherObj || !voucherObj.code || !(voucherObj.amountUsed > 0)) return;
      const newRemaining = Math.max(0, Number(voucherObj.remainingBalance || 0) - Number(voucherObj.amountUsed || 0));
      try {
        await db.from("gift_vouchers")
          .update({ remaining_balance: newRemaining, is_active: newRemaining > 0 })
          .eq("code", voucherObj.code);
        await db.from("gift_voucher_redemptions")
          .insert([{
            voucher_code: voucherObj.code,
            order_number: orderNumber,
            amount_used: voucherObj.amountUsed
          }]);
      } catch (e) {
        console.warn("Gift voucher redemption sync warning:", e);
      }
    }

    function validatePaymentModeSmart(selectEl, errEl) {
      const val = String(selectEl?.value || "").trim();
      const card = document.getElementById("payment-method-card");
      if (!val) {
        selectEl?.setCustomValidity("");
        if (errEl) {
          errEl.textContent = "";
          errEl.classList.add("hidden");
          errEl.style.setProperty("display", "none", "important");
        }
        card?.classList.add("payment-mode-alert");
        selectEl?.classList.add("ring-2", "ring-amber-400");
        selectEl?.scrollIntoView({ behavior: "smooth", block: "center" });
        try { selectEl?.focus({ preventScroll: true }); } catch (_e) { selectEl?.focus(); }
        return false;
      }
      selectEl?.setCustomValidity("");
      card?.classList.remove("payment-mode-alert");
      selectEl?.classList.remove("ring-2", "ring-amber-400", "ring-rose-400");
      return true;
    }

    function getCartItemEtaLabel(idx = 0) {
      const base = new Date();
      if (idx % 3 === 1) return "Delivery in 26 mins";
      const days = idx % 2 === 0 ? 1 : 2;
      const dt = new Date(base.getTime() + days * 24 * 60 * 60 * 1000);
      return "Estimated delivery by " + dt.toLocaleDateString("en-IN", { day: "2-digit", month: "short", year: "numeric" });
    }

    function computeCheckoutPricing() {
      const items = Array.isArray(cart) ? cart : [];
      const itemCount = items.reduce((s, i) => s + Number(i.qty || 1), 0);
      const totalMrp = items.reduce((s, i) => s + Number(i.mrp || i.price || 0) * Number(i.qty || 1), 0);
      const subtotal = items.reduce((s, i) => s + Number(i.price || 0) * Number(i.qty || 1), 0);
      const mrpDiscount = Math.max(0, totalMrp - subtotal);

      let couponDiscount = 0;
      if (appliedCoupon && subtotal > 0) {
        const rule = getSyncedCouponRule(appliedCoupon.code);
        const usedCount = getCouponUsageCount(appliedCoupon.code);
        const calc = calculateSyncedCouponDiscount(rule, subtotal, usedCount);
        if (calc.valid) {
          couponDiscount = calc.discount;
        }
      }

      const afterCoupon = Math.max(0, subtotal - couponDiscount);
      const fees = { ...FALLBACK_STORE_FEES, ...(syncedStoreFees || {}) };
      const platformFee = afterCoupon > 0 ? Number(fees.platform_fee ?? 23) : 0;
      const handlingFee = afterCoupon > 0 ? Number(fees.handling_fee ?? 0) : 0;
      const freeAbove = Number(fees.free_delivery_above || 0);
      const deliveryFee = (afterCoupon > 0 && !(freeAbove > 0 && afterCoupon >= freeAbove))
        ? Number(fees.delivery_fee ?? 0)
        : 0;
      const payMode = String(document.getElementById("cust-payment")?.value || "");
      const codFee = /cod/i.test(payMode) ? Number(fees.cod_fee ?? 0) : 0;
      const beforeVoucher = Math.round(afterCoupon + platformFee + handlingFee + deliveryFee + codFee);

      let voucherDiscount = 0;
      if (appliedGiftVoucher && beforeVoucher > 0) {
        voucherDiscount = Math.max(0, Math.min(beforeVoucher, Number(appliedGiftVoucher.remainingBalance || 0)));
        appliedGiftVoucher.amountUsed = voucherDiscount;
      } else if (appliedGiftVoucher) {
        appliedGiftVoucher.amountUsed = 0;
      }

      const totalAmount = Math.max(0, beforeVoucher - voucherDiscount);

      return {
        itemCount,
        totalMrp,
        subtotal,
        mrpDiscount,
        couponDiscount,
        voucherDiscount,
        platformFee,
        handlingFee,
        deliveryFee,
        codFee,
        totalAmount
      };
    }

    function syncCouponApplyButton() {
      const btn = document.getElementById("coupon-apply-btn");
      const tick = document.getElementById("coupon-apply-tick");
      const label = document.getElementById("coupon-apply-label");
      const inputVal = String(document.getElementById("coupon-code-input")?.value || "").trim().toUpperCase();
      const isApplied = Boolean(appliedCoupon && inputVal === appliedCoupon.code);

      if (tick) tick.classList.toggle("hidden", !isApplied);
      if (label) label.textContent = isApplied ? "Applied" : "Apply";
      if (btn) {
        btn.className = isApplied
          ? "px-4 py-2 bg-emerald-600 hover:bg-emerald-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1"
          : "px-4 py-2 bg-[#2874f0] hover:bg-blue-700 text-white font-extrabold rounded-full text-xs shrink-0 inline-flex items-center gap-1";
      }
    }

    function syncCouponChipsUi() {
      const container = document.getElementById("admin-coupon-chips");
      const pill = document.getElementById("coupon-sync-status-pill");
      const activeCode = appliedCoupon?.code || "";
      const list = Array.isArray(syncedStoreCoupons) ? syncedStoreCoupons : [];

      if (pill) {
        pill.textContent = list.length ? `${list.length} Admin Offer${list.length > 1 ? "s" : ""}` : "No Admin Coupon";
        pill.className = list.length
          ? "px-2.5 py-0.5 rounded-full bg-teal-50 text-teal-800 border border-teal-200 text-[10px] font-extrabold"
          : "px-2.5 py-0.5 rounded-full bg-slate-100 text-slate-600 border border-slate-200 text-[10px] font-extrabold";
      }

      if (!container) return;
      if (!list.length) {
        container.innerHTML = `<div class="w-full text-[11px] text-slate-500 font-semibold py-1">No active coupons published from Admin Panel yet.</div>`;
        syncCouponApplyButton();
        return;
      }

      container.innerHTML = list.map((c) => {
        const usedCount = getCouponUsageCount(c.code);
        const isUsed = (c.first_order_only && usedCount > 0) || (c.max_uses_per_user > 0 && usedCount >= c.max_uses_per_user);
        const isActive = activeCode === c.code;
        const cls = [
          "coupon-dashed-chip",
          isActive ? "coupon-active" : "",
          isUsed && !isActive ? "coupon-used" : ""
        ].filter(Boolean).join(" ");
        const condText = isUsed ? "Already used" : c.subtitle;
        return `
          <button type="button" id="coupon-chip-${c.code}" onclick="quickApplyCoupon('${c.code.replace(/'/g, "\\'")}')" class="${cls}">
            <span class="coupon-circle-badge">%</span>
            <span>${isUsed ? `${c.code} (Used)` : c.code}</span>
            <span class="coupon-cond">${condText}</span>
          </button>
        `;
      }).join("");

      syncCouponApplyButton();
    }

    function applyCouponCode(overrideCode) {
      const input = document.getElementById("coupon-code-input");
      const rawCode = String(overrideCode || input?.value || "").trim().toUpperCase();
      const feedback = document.getElementById("coupon-feedback");
      if (input && overrideCode) input.value = rawCode;

      if (!rawCode) {
        appliedCoupon = null;
        if (feedback) { feedback.textContent = "Coupon cleared."; feedback.className = "text-[11px] font-semibold text-slate-600"; }
        syncCouponChipsUi();
        refreshCheckoutPriceSummary();
        return;
      }

      const subtotal = cart.reduce((s, i) => s + Number(i.price || 0) * Number(i.qty || 1), 0);
      const rule = getSyncedCouponRule(rawCode);

      if (!rule) {
        appliedCoupon = null;
        if (feedback) {
          feedback.textContent = syncedStoreCoupons.length
            ? `Invalid coupon code. Available: ${syncedStoreCoupons.map(c => c.code).join(", ")}.`
            : "Coupon not found in Admin Panel.";
          feedback.className = "text-[11px] font-bold text-rose-600";
        }
        syncCouponChipsUi();
        refreshCheckoutPriceSummary();
        return;
      }

      const usedCount = getCouponUsageCount(rule.code);
      const calc = calculateSyncedCouponDiscount(rule, subtotal, usedCount);
      if (!calc.valid) {
        appliedCoupon = null;
        if (feedback) {
          feedback.textContent = `${rule.code}: ${calc.reason}.`;
          feedback.className = "text-[11px] font-bold text-rose-600";
        }
      } else {
        appliedCoupon = {
          code: rule.code,
          label: rule.code,
          discount: calc.discount,
          minSubtotal: rule.min_order,
          firstOrderOnly: rule.first_order_only
        };
        if (feedback) {
          feedback.textContent = `✓ Applied ${rule.code} (₹${calc.discount.toLocaleString("en-IN")} off).`;
          feedback.className = "text-[11px] font-bold text-teal-800";
        }
      }

      syncCouponChipsUi();
      refreshCheckoutPriceSummary();
    }

    function quickApplyCoupon(code) {
      const normalized = String(code || "").trim().toUpperCase();
      const input = document.getElementById("coupon-code-input");
      const feedback = document.getElementById("coupon-feedback");
      if (input) input.value = normalized;
      if (feedback) {
        if (appliedCoupon?.code === normalized) {
          feedback.textContent = `${normalized} is currently applied. Click Apply again or enter another code.`;
          feedback.className = "text-[11px] font-semibold text-teal-800";
        } else {
          feedback.textContent = `${normalized} selected — click Apply to apply coupon.`;
          feedback.className = "text-[11px] font-semibold text-slate-600";
        }
      }
      syncCouponApplyButton();
    }

    function refreshCheckoutPriceSummary() {
      const p = computeCheckoutPricing();
      const heading = document.getElementById("price-details-heading");
      if (heading) heading.textContent = `PRICE DETAILS (${p.itemCount} ${p.itemCount === 1 ? "Item" : "Items"})`;

      const setText = (id, val) => { const el = document.getElementById(id); if (el) el.textContent = val; };
      setText("summary-total-mrp", `₹${p.totalMrp.toLocaleString("en-IN")}`);
      setText("summary-mrp-discount", `- ₹${p.mrpDiscount.toLocaleString("en-IN")}`);
      setText("summary-coupon-tag", appliedCoupon && p.couponDiscount > 0 ? `(${appliedCoupon.code})` : "");
      setText("summary-coupon-discount", `- ₹${p.couponDiscount.toLocaleString("en-IN")}`);
      setText("summary-voucher-tag", appliedGiftVoucher && p.voucherDiscount > 0 ? `(${appliedGiftVoucher.code})` : "");
      setText("summary-voucher-discount", `- ₹${p.voucherDiscount.toLocaleString("en-IN")}`);
      setText("summary-platform-fee", p.platformFee > 0 ? `₹${p.platformFee}` : (syncedStoreFees.show_zero_as_free === false ? "₹0" : "FREE"));
      setText("summary-handling-fee", p.handlingFee > 0 ? `₹${p.handlingFee}` : (syncedStoreFees.show_zero_as_free === false ? "₹0" : "FREE"));
      setText("summary-total-amount", `₹${p.totalAmount.toLocaleString("en-IN")}`);
      setText("upi-pay-amount", `₹${p.totalAmount.toLocaleString("en-IN")}`);

      if (appliedGiftVoucher) {
        const remLeft = Math.max(0, Number(appliedGiftVoucher.remainingBalance || 0) - p.voucherDiscount);
        setText("voucher-balance-pill", `Bal ₹${remLeft.toLocaleString("en-IN")}`);
        const fb = document.getElementById("gift-voucher-feedback");
        if (fb && appliedGiftVoucher.code) {
          fb.textContent = `✓ ${appliedGiftVoucher.code} applied (₹${p.voucherDiscount.toLocaleString("en-IN")} used, ₹${remLeft.toLocaleString("en-IN")} left).`;
          fb.className = "font-bold text-[#1d4ed8]";
        }
      }

      const etaList = document.getElementById("checkout-items-eta-list");
      if (etaList) {
        if (!cart.length) {
          etaList.innerHTML = `<div class="py-2 text-slate-400">No items in cart.</div>`;
        } else {
          etaList.innerHTML = cart.map((item, idx) => `
            <div class="py-2 flex items-center gap-2.5">
              <img src="${item.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" class="w-10 h-10 rounded-lg object-cover border border-slate-200 shrink-0" />
              <div class="min-w-0 flex-1">
                <div class="font-bold text-slate-900 truncate">${item.name} &times; ${item.qty}</div>
                <div class="text-[11px] font-semibold text-slate-600">${getCartItemEtaLabel(idx)}</div>
              </div>
              <div class="font-extrabold text-slate-900 shrink-0">₹${(item.price * item.qty).toLocaleString("en-IN")}</div>
            </div>
          `).join("");
        }
      }

      const upiId = SUPABASE_CONFIG?.UPI_ID || "store@upi";
      const linkEl = document.getElementById("upi-intent-link");
      if (linkEl) {
        linkEl.href = `upi://pay?pa=${encodeURIComponent(upiId)}&pn=${encodeURIComponent(SUPABASE_CONFIG?.UPI_NAME || "eBuy.in")}&am=${p.totalAmount}&cu=INR`;
      }
    }

    function getAdminExpectedDeliveryRaw(orderObj) {
      const meta = parseOrderMetadata(orderObj?.metadata);
      return (
        orderObj?.expected_delivery_at ||
        orderObj?.expected_delivery_date ||
        orderObj?.expected_delivery ||
        meta?.expected_delivery_at ||
        meta?.expected_delivery_date ||
        meta?.expected_delivery ||
        ""
      );
    }

    function getExpectedDeliveryDate(orderObj) {
      const raw = getAdminExpectedDeliveryRaw(orderObj);
      if (raw) {
        const str = String(raw).trim();
        const isoMatch = str.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        if (isoMatch) {
          const dt = new Date(Number(isoMatch[1]), Number(isoMatch[2]) - 1, Number(isoMatch[3]));
          if (!Number.isNaN(dt.getTime())) return dt;
        }
        const parsed = new Date(str);
        if (!Number.isNaN(parsed.getTime())) return parsed;
      }
      const base = orderObj?.created_at ? new Date(orderObj.created_at) : new Date();
      const safeBase = Number.isNaN(base.getTime()) ? new Date() : base;
      return new Date(safeBase.getTime() + 24 * 60 * 60 * 1000);
    }

    function formatExpectedDeliveryLabel(orderObj) {
      const raw = getAdminExpectedDeliveryRaw(orderObj);
      if (raw) {
        const str = String(raw).trim();
        const isoMatch = str.match(/^(\d{4})-(\d{2})-(\d{2})$/);
        const dt = isoMatch
          ? new Date(Number(isoMatch[1]), Number(isoMatch[2]) - 1, Number(isoMatch[3]))
          : new Date(str);
        if (!Number.isNaN(dt.getTime())) {
          return dt.toLocaleDateString("en-IN", {
            day: "2-digit",
            month: "short",
            year: "numeric"
          });
        }
        return str;
      }
      const dt = getExpectedDeliveryDate(orderObj);
      return dt.toLocaleDateString("en-IN", {
        day: "2-digit",
        month: "short",
        year: "numeric"
      });
    }

    function readJsonSafe(key, fallback) {
      try {
        const raw = localStorage.getItem(key);
        return raw ? JSON.parse(raw) : fallback;
      } catch (_e) {
        return fallback;
      }
    }

    function readProductsCache() {
      try {
        const raw = sessionStorage.getItem(PRODUCTS_CACHE_KEY);
        if (!raw) return null;
        const parsed = JSON.parse(raw);
        if (!parsed || !Array.isArray(parsed.data)) return null;
        return { data: parsed.data, ts: Number(parsed.ts || 0) };
      } catch (_e) {
        return null;
      }
    }

    function writeProductsCache(data) {
      try {
        sessionStorage.setItem(PRODUCTS_CACHE_KEY, JSON.stringify({ ts: Date.now(), data }));
      } catch (_e) {}
    }

    function getAdminProductMerch(p) {
      const meta = parseOrderMetadata(p?.metadata);
      const localMap = readJsonSafe(ADMIN_CATALOG_META_KEY, {});
      const local = localMap[String(p?.id ?? "")] || {};
      const best_seller = Boolean(p?.is_best_seller ?? p?.best_seller ?? meta?.best_seller ?? local?.best_seller ?? false);
      const special_discount = Math.max(0, Math.min(95, Number(p?.special_discount ?? meta?.special_discount ?? local?.special_discount ?? 0) || 0));
      const admin_rating = Math.max(0, Math.min(5, Number(p?.admin_rating ?? meta?.admin_rating ?? local?.admin_rating ?? 0) || 0));
      const admin_comment = String(p?.admin_comment ?? meta?.admin_comment ?? local?.admin_comment ?? "").trim();
      return { best_seller, special_discount, admin_rating, admin_comment };
    }

    function getEffectiveProductPrice(p) {
      const base = Number(p?.price || 0);
      const merch = getAdminProductMerch(p);
      if (merch.special_discount > 0 && base > 0) {
        return Math.round(base * (1 - merch.special_discount / 100));
      }
      return base;
    }

    function findCatalogProductForItem(item) {
      const key = String(item?.article || item?.article_code || item?.sku || item?.id || "").trim().toLowerCase();
      const uanKey = String(item?.uan_code || item?.uanCode || item?.uan || item?.ean || item?.barcode || "").trim().toLowerCase();
      const name = String(item?.name || "").trim().toLowerCase();
      const catalogPools = [
        ...(Array.isArray(allProducts) ? allProducts : []),
        ...(readProductsCache()?.data || [])
      ];
      return catalogPools.find((p) => {
        const pKeys = [p?.id, p?.sku, p?.article, p?.article_code].map(v => String(v || "").trim().toLowerCase()).filter(Boolean);
        const pUans = [p?.uan_code, p?.uanCode, p?.uan, p?.ean, p?.barcode].map(v => String(v || "").trim().toLowerCase()).filter(Boolean);
        const pName = String(p?.name || "").trim().toLowerCase();
        if (uanKey && pUans.includes(uanKey)) return true;
        if (key && pKeys.includes(key)) return true;
        if (name && pName && (pName === name || name.includes(pName) || pName.includes(name))) return true;
        return false;
      }) || null;
    }

    function resolveInvoiceItemImage(item) {
      const direct = item?.image_url || item?.image || item?.img || item?.photo || item?.thumbnail || "";
      if (typeof direct === "string" && /^(https?:\/\/|data:image\/|blob:)/i.test(direct.trim())) {
        return direct.trim();
      }
      const matched = findCatalogProductForItem(item);
      return matched?.image_url ? String(matched.image_url).trim() : FALLBACK_IMG;
    }

    function getItemMonogram(item) {
      const words = String(item?.name || "eBuy").trim().split(/\s+/).filter(Boolean);
      const letters = words.slice(0, 2).map(w => w[0]).join("").toUpperCase();
      return letters || "eB";
    }

    function getItemSize(item, _index = 0) {
      const matched = findCatalogProductForItem(item);
      const raw = String(
        item?.size ??
        item?.selected_size ??
        item?.variant_size ??
        item?.product_size ??
        matched?.size ??
        matched?.selected_size ??
        matched?.variant_size ??
        ""
      ).trim();
      if (!raw || /^(n\/a|na|null|undefined|-)$/i.test(raw)) return "N/A";
      const upper = raw.toUpperCase();
      if (upper === "FREE SIZE" || upper === "FREESIZE") return "Free Size";
      if (upper === "STANDARD" || upper === "STD") return "Standard";
      return raw;
    }

    function getItemUanCode(item, _index = 0) {
      const matched = findCatalogProductForItem(item);
      const raw = String(
        item?.uan_code ??
        item?.uanCode ??
        item?.uan ??
        item?.ean ??
        item?.barcode ??
        matched?.uan_code ??
        matched?.uanCode ??
        matched?.uan ??
        matched?.ean ??
        matched?.barcode ??
        ""
      ).trim();
      return raw || "N/A";
    }

    function getItemArticleCode(item, _index = 0) {
      const matched = findCatalogProductForItem(item);
      const raw = String(
        item?.article ??
        item?.article_code ??
        item?.articleCode ??
        item?.sku ??
        matched?.article ??
        matched?.article_code ??
        matched?.sku ??
        ""
      ).trim();
      if (!raw || /^(n\/a|na|null|undefined|-)$/i.test(raw)) return "N/A";
      const parts = [...new Set(raw.split("/").map(s => s.trim()).filter(Boolean))]
        .sort((a, b) => b.length - a.length);
      const deduped = [];
      for (const code of parts) {
        if (deduped.some(existing => existing.toLowerCase().startsWith(code.toLowerCase()))) continue;
        deduped.push(code);
      }
      return deduped.join(" / ");
    }

    function formatSmartInvoiceAddress(orderObj) {
      const rawAddr = String(orderObj?.address || "").trim();
      const city = String(orderObj?.city || "").trim();
      const pincode = String(orderObj?.pincode || "").trim();
      const parts = rawAddr
        .split(",")
        .map(p => p.trim())
        .filter(Boolean);

      const seen = new Set();
      const cleaned = [];
      for (const part of parts) {
        const norm = part.toLowerCase().replace(/[^a-z0-9\u0900-\u097f]/g, "");
        if (!norm) continue;
        if (city && norm === city.toLowerCase().replace(/[^a-z0-9\u0900-\u097f]/g, "")) continue;
        if (seen.has(norm)) continue;
        seen.add(norm);
        cleaned.push(part);
      }

      const addrBody = cleaned.join(", ");
      const cityPart = city ? `, ${city}` : "";
      const pinPart = pincode ? ` - ${pincode}` : "";
      return `${addrBody}${cityPart}${pinPart}`.replace(/^,\s*/, "");
    }

    function getDisplayPaymentStatus(o) {
      const method = String(o?.payment_method || "").toUpperCase();
      const status = String(o?.payment_status || "");
      const orderStatus = String(o?.order_status || "");
      if (/deliver/i.test(orderStatus) && !/cancel|refund/i.test(status) && !/cancel/i.test(orderStatus)) {
        if (method === "COD") return "COD Paid";
        if (method === "UPI") return "UPI Paid";
      }
      return status;
    }

    function getOrderReview(order) {
      const key = String(order?.order_number || "");
      const local = orderReviewsMap[key] || {};
      const meta = parseOrderMetadata(order?.metadata);
      const rating = Number(local.rating ?? order?.rating ?? meta?.rating ?? 0) || 0;
      const comment = String(local.comment ?? order?.review_comment ?? meta?.review_comment ?? "");
      const submitted = Boolean(
        local.submitted ??
        order?.review_submitted ??
        meta?.review_submitted ??
        (rating > 0 && comment.trim().length > 0)
      );
      return { rating, comment, submitted };
    }

    function saveLocalOrderReview(orderNumber, rating, comment, submitted = false) {
      orderReviewsMap[String(orderNumber)] = {
        rating: Number(rating) || 0,
        comment: String(comment || ""),
        submitted: Boolean(submitted),
        updated_at: new Date().toISOString()
      };
      localStorage.setItem(REVIEWS_STORAGE_KEY, JSON.stringify(orderReviewsMap));

      const adminMap = readJsonSafe(ADMIN_CUSTOMER_REVIEWS_KEY, {});
      adminMap[String(orderNumber)] = {
        rating: Number(rating) || 0,
        comment: String(comment || ""),
        updated_at: Date.now()
      };
      const orderObj = cachedOrdersList.find(x => x.order_number === orderNumber);
      (Array.isArray(orderObj?.items) ? orderObj.items : []).forEach(it => {
        const k = it?.product_id || it?.id || it?.sku;
        if (k) {
          adminMap[String(k)] = {
            rating: Number(rating) || 0,
            comment: String(comment || ""),
            updated_at: Date.now()
          };
        }
      });
      localStorage.setItem(ADMIN_CUSTOMER_REVIEWS_KEY, JSON.stringify(adminMap));
    }

    function setOrderRatingDraft(orderNumber, starValue) {
      const o = cachedOrdersList.find(x => x.order_number === orderNumber);
      const current = getOrderReview(o || { order_number: orderNumber });
      if (current.submitted) return;
      const commentInput = document.getElementById(`review-comment-${orderNumber}`);
      const commentVal = commentInput ? commentInput.value : current.comment;
      saveLocalOrderReview(orderNumber, starValue, commentVal, false);
      if (o) {
        o.rating = starValue;
        o.review_comment = commentVal;
      }
      renderOrderCards(cachedOrdersList);
    }

    async function saveOrderReview(orderNumber) {
      const o = cachedOrdersList.find(x => x.order_number === orderNumber);
      const current = getOrderReview(o || { order_number: orderNumber });
      if (current.submitted) return;

      const commentInput = document.getElementById(`review-comment-${orderNumber}`);
      const commentVal = (commentInput ? commentInput.value : current.comment || "").trim();
      const ratingVal = current.rating || 0;

      if (!ratingVal && !commentVal) {
        return showEbuyToast("Please select a rating or write a comment.", "error");
      }

      saveLocalOrderReview(orderNumber, ratingVal, commentVal, true);
      if (o) {
        o.rating = ratingVal;
        o.review_comment = commentVal;
        o.review_submitted = true;
      }
      document.getElementById(`review-box-${orderNumber}`)?.remove();
      renderOrderCards(cachedOrdersList);

      if (db) {
        try {
          const filterCol = o?.id ? "id" : "order_number";
          const filterVal = o?.id ? o.id : orderNumber;
          const nextMeta = {
            ...parseOrderMetadata(o?.metadata),
            rating: ratingVal || null,
            review_comment: commentVal || null,
            review_submitted: true,
            review_submitted_at: new Date().toISOString()
          };
          const nextHistory = [
            ...(Array.isArray(o?.tracking_history) ? o.tracking_history : []),
            {
              status: "Review Submitted",
              rating: ratingVal || null,
              comment: commentVal || "",
              time: new Date().toLocaleString()
            }
          ];

          let { error } = await db.from("orders")
            .update({
              rating: ratingVal || null,
              review_comment: commentVal || null,
              review_submitted: true,
              metadata: nextMeta,
              tracking_history: nextHistory
            })
            .eq(filterCol, filterVal);

          if (error && /review_submitted|metadata|column/i.test(error.message || "")) {
            const retry = await db.from("orders")
              .update({
                rating: ratingVal || null,
                review_comment: commentVal || null,
                tracking_history: nextHistory
              })
              .eq(filterCol, filterVal);
            error = retry.error;
          }
          if (error) {
            await db.from("orders")
              .update({ rating: ratingVal || null, review_comment: commentVal || null })
              .eq(filterCol, filterVal);
          }
        } catch (_e) {}
      }

      showEbuyToast("Rating & comment submitted!", "success", 1);
    }

    function dismissOrderSuccessPopup() {
      clearTimeout(successPopupTimer);
      const popup = document.getElementById("ebuy-order-success-popup");
      if (!popup) return;
      popup.classList.remove("success-open");
      setTimeout(() => {
        if (!popup.classList.contains("success-open")) popup.classList.add("hidden");
      }, 280);
    }

    function showSmartOrderSuccessPopup(orderObj) {
      const popup = document.getElementById("ebuy-order-success-popup");
      if (!popup || !orderObj) return;
      const modeEl = document.getElementById("success-popup-mode");
      const subEl = document.getElementById("success-popup-sub");
      if (modeEl) modeEl.textContent = String(orderObj.payment_method || "ORDER").toUpperCase();
      if (subEl) {
        subEl.textContent = `${orderObj.order_number} • ₹${Number(orderObj.total_amount || 0).toLocaleString("en-IN")} • Invoice ready`;
      }
      popup.classList.remove("hidden");
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          popup.classList.add("success-open");
        });
      });
      clearTimeout(successPopupTimer);
      successPopupTimer = setTimeout(() => dismissOrderSuccessPopup(), 4200);
    }

    function showEbuyToast(_msg, _tone = "dark", _repeat = 1) {
      toastTimers.forEach(t => clearTimeout(t));
      toastTimers = [];
      const el = document.getElementById("ebuy-toast");
      if (el) {
        el.classList.add("hidden");
        el.style.setProperty("display", "none", "important");
      }
    }

    function buildHeavyDiscountDigestCards() {
      const heavy = allProducts
        .map(p => ({ ...p, _disc: getProductDiscount(p) }))
        .filter(p => p._disc >= 50)
        .sort((a, b) => b._disc - a._disc);

      const groupByTier = (minD, maxD, labelPrefix, fallbackSub) => {
        const items = heavy.filter(p => p._disc >= minD && p._disc <= maxD);
        if (!items.length) return null;
        const names = [...new Set(items.map(i => i.category || i.name).filter(Boolean))].slice(0, 2).join(" & ");
        const topDisc = Math.max(...items.map(i => i._disc));
        return {
          minDisc: minD,
          headline: labelPrefix,
          subline: `${topDisc >= 70 ? "Up To" : "Min."} ${minD}% Off | ${names || fallbackSub}`,
          timeLabel: "now"
        };
      };

      const cards = [
        groupByTier(70, 100, "Dil se picked for you...", "Flash Clearance"),
        groupByTier(60, 69, "Pyar bhare savings...", "Top Brands"),
        groupByTier(50, 59, "Dil khush ho jayega...", "Best Sellers")
      ].filter(Boolean);

      if (cards.length) return cards.slice(0, 3);

      return [
        { minDisc: 50, headline: "Dil se picked for you...", subline: "Min. 55% Off | Top Picks & Specials", timeLabel: "now" },
        { minDisc: 20, headline: "Pyar bhare savings...", subline: "Min. 50% Off | Daily Essentials", timeLabel: "now" },
        { minDisc: 1, headline: "Dil khush ho jayega...", subline: "Up To 80% Off | Deals 365", timeLabel: "now" }
      ];
    }

    function dismissPromoStack() {
      clearTimeout(promoHideTimer);
      document.getElementById("ebuy-promo-stack")?.classList.remove("promo-open");
    }

    function expandPromoStack(autoDismissMs = 5000) {
      if (!hasPromoDigest) return;
      const stack = document.getElementById("ebuy-promo-stack");
      if (!stack) return;
      requestAnimationFrame(() => {
        stack.classList.add("promo-open");
      });
      clearTimeout(promoHideTimer);
      if (autoDismissMs > 0) {
        promoHideTimer = setTimeout(() => dismissPromoStack(), autoDismissMs);
      }
    }

    function openHeavyDiscountDigest(minDisc = 50) {
      dismissPromoStack();
      openDiscountPage(minDisc);
    }

    function showHeavyDiscountStack(autoDismissMs = 5000) {
      const stack = document.getElementById("ebuy-promo-stack");
      const list = document.getElementById("ebuy-promo-items");
      if (!stack || !list) return;
      const cards = buildHeavyDiscountDigestCards();
      list.innerHTML = cards.map(c => `
        <button type="button" onclick="openHeavyDiscountDigest(${c.minDisc})"
          class="w-full text-left px-5 py-4 hover:bg-[#fee2e2] active:bg-[#fecaca] transition-colors flex items-center justify-between gap-3">
          <div class="min-w-0">
            <div class="text-sm font-extrabold text-[#b91c1c] truncate">
              ${c.headline} <span class="font-semibold text-slate-600">&bull; Shop Now... &bull; ${c.timeLabel}</span>
            </div>
            <div class="text-[15px] font-bold text-slate-900 truncate mt-1">${c.subline}</div>
          </div>
          <span class="w-5 h-5 rounded-full bg-[#fde047] text-[#1d4ed8] text-xs font-black flex items-center justify-center italic shrink-0 leading-none">e</span>
        </button>
      `).join("");
      hasPromoDigest = true;
      stack.classList.remove("promo-open");
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          stack.classList.add("promo-open");
        });
      });
      clearTimeout(promoHideTimer);
      if (autoDismissMs > 0) {
        promoHideTimer = setTimeout(() => dismissPromoStack(), autoDismissMs);
      }
    }

    (function setupPromoSwipeGestures() {
      document.addEventListener("touchstart", (e) => {
        if (!e.touches || !e.touches.length) return;
        promoTouchStartY = e.touches[0].clientY;
      }, { passive: true });

      document.addEventListener("touchend", (e) => {
        if (!hasPromoDigest || !e.changedTouches || !e.changedTouches.length) return;
        const endY = e.changedTouches[0].clientY;
        const deltaY = endY - promoTouchStartY;
        const stack = document.getElementById("ebuy-promo-stack");
        const isOpen = stack?.classList.contains("promo-open");

        if (!isOpen && promoTouchStartY < 96 && deltaY > 42) {
          expandPromoStack(5000);
        } else if (isOpen && deltaY < -35) {
          dismissPromoStack();
        }
      }, { passive: true });
    })();

    window.addEventListener("storage", (e) => {
      if (e.key === STORE_COUPONS_KEY || e.key === STORE_FEES_KEY || e.key === COUPON_USAGE_STORAGE_KEY) {
        loadSyncedStoreCouponsAndFees(db).then(() => {
          syncCouponChipsUi();
          refreshCheckoutPriceSummary();
        });
      }
    });

    function autoSaveProfileFromCheckout() {
      const next = {
        ...(savedCustomer || {}),
        name: (document.getElementById("cust-name")?.value || "").trim(),
        email: (document.getElementById("cust-email")?.value || "").trim(),
        phone: (document.getElementById("cust-phone")?.value || "").trim(),
        house: (document.getElementById("cust-house")?.value || "").trim(),
        street: (document.getElementById("cust-street")?.value || "").trim(),
        nearby: (document.getElementById("cust-nearby")?.value || "").trim(),
        address: (document.getElementById("cust-address")?.value || "").trim(),
        city: (document.getElementById("cust-city")?.value || "").trim(),
        pincode: (document.getElementById("cust-pincode")?.value || "").trim()
      };
      const hasAny = Object.values(next).some(v => Boolean(v));
      if (!hasAny) return;
      savedCustomer = next;
      localStorage.setItem("ebuy_customer_profile", JSON.stringify(savedCustomer));
      syncAddressHeader();
      handleSessionUpdate(currentUser);
      syncCouponChipsUi();
      refreshCheckoutPriceSummary();
    }

    function goHome() {
      const searchEl = document.getElementById("search-input");
      if (searchEl) searchEl.value = "";
      selectedCategory = "All";
      const sortEl = document.getElementById("sort-select");
      if (sortEl) sortEl.value = "newest";
      renderCategories();
      applyProductFilters();
      ["auth-modal", "cart-modal", "checkout-modal", "upi-confirm-modal", "orders-modal", "cancel-reason-modal", "invoice-modal", "discount-modal", "mobile-accessories-modal"].forEach(id => {
        document.getElementById(id)?.classList.add("hidden");
      });
      syncBodyScrollLock();
      window.scrollTo({ top: 0, behavior: "smooth" });
    }

    function openMinutesEssentials() {
      goHome();
      const sortEl = document.getElementById("sort-select");
      if (sortEl) sortEl.value = "price-low";
      applyProductFilters();
      document.getElementById("products-grid")?.scrollIntoView({ behavior: "smooth", block: "start" });
    }

    function openStyleCategory() {
      const styleCats = ["Fashion", "Men", "Women", "Shoes", "Watches"];
      const matched = allProducts.find(p => styleCats.includes(p.category));
      selectedCategory = matched ? matched.category : "All";
      renderCategories();
      applyProductFilters();
      document.getElementById("products-grid")?.scrollIntoView({ behavior: "smooth", block: "start" });
    }

    function getProductDiscount(p) {
      const merch = getAdminProductMerch(p);
      if (merch.special_discount > 0) return merch.special_discount;
      if (p.discount_percent && Number(p.discount_percent) > 0) return Number(p.discount_percent);
      const mrp = Number(p.mrp || 0);
      const price = Number(p.price || 0);
      return mrp > price ? Math.round(((mrp - price) / mrp) * 100) : 0;
    }

    function openDiscountPage(minPercent = 1) {
      renderDiscountProducts(minPercent);
      document.getElementById("discount-modal").classList.remove("hidden");
      resetModalScroll("discount-modal");
      syncBodyScrollLock();
    }

    function closeDiscountPage() {
      document.getElementById("discount-modal").classList.add("hidden");
      syncBodyScrollLock();
    }

    function renderDiscountProducts(minPercent = 1) {
      document.querySelectorAll(".disc-chip").forEach(btn => {
        const active = Number(btn.getAttribute("data-disc-min")) === minPercent;
        btn.className = active
          ? "disc-chip px-3 py-1 rounded-full text-xs font-extrabold bg-[#dc2626] text-white whitespace-nowrap"
          : "disc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap";
      });

      const deals = allProducts
        .map(p => ({ ...p, _disc: getProductDiscount(p), _price: getEffectiveProductPrice(p) }))
        .filter(p => p._disc >= minPercent)
        .sort((a, b) => b._disc - a._disc);

      document.getElementById("discount-count-label").textContent = `${deals.length} discounted items available`;

      const grid = document.getElementById("discount-products-grid");
      if (!deals.length) {
        grid.innerHTML = `<div class="col-span-full text-center py-12 text-slate-500 text-sm font-semibold">No products are available in this range (${minPercent}%+ OFF) right now.</div>`;
        return;
      }

      grid.innerHTML = deals.map(p => {
        const saveAmt = p.mrp > p._price ? Math.round(Number(p.mrp) - Number(p._price)) : 0;
        return `
          <div class="bg-white border border-slate-200 rounded-xl overflow-hidden flex flex-col justify-between shadow-2xs">
            <div>
              <div class="relative aspect-square bg-slate-100">
                <img src="${p.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" alt="${p.name}" class="w-full h-full object-cover" loading="lazy" />
                <span class="absolute top-1.5 left-1.5 bg-[#dc2626] text-white text-[10px] font-extrabold px-2 py-0.5 rounded-md shadow-2xs">&darr; ${p._disc}% OFF</span>
              </div>
              <div class="p-2.5">
                <p class="text-[10px] font-bold text-[#2874f0] uppercase">${p.category || "Deal"}</p>
                <h4 class="text-xs font-bold line-clamp-2 mt-0.5 text-slate-900">${p.name}</h4>
                <p class="text-[10px] text-slate-400 mt-0.5">${p.size || "-"} &bull; ${p.sku || "-"}</p>
              </div>
            </div>
            <div class="px-2.5 pb-2.5">
              <div class="flex items-baseline gap-1.5 mb-0.5">
                <span class="text-sm font-extrabold text-slate-900">&#8377;${Number(p._price).toLocaleString("en-IN")}</span>
                ${p.mrp > p._price ? `<span class="text-[10px] text-slate-400 line-through">&#8377;${Number(p.mrp).toLocaleString("en-IN")}</span>` : ""}
              </div>
              ${saveAmt > 0 ? `<p class="text-[10px] font-bold text-emerald-700 mb-1.5">You save &#8377;${saveAmt.toLocaleString("en-IN")}</p>` : `<div class="mb-1.5"></div>`}
              <button onclick="addToCart('${p.id}'); closeDiscountPage();" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white text-xs font-bold py-1.5 rounded-lg">
                Add to Cart
              </button>
            </div>
          </div>
        `;
      }).join("");
    }

    function openMobileAccessoriesPage(subFilter = "all") {
      renderMobileAccessories(subFilter);
      document.getElementById("mobile-accessories-modal").classList.remove("hidden");
      resetModalScroll("mobile-accessories-modal");
      syncBodyScrollLock();
    }

    function closeMobileAccessoriesPage() {
      document.getElementById("mobile-accessories-modal").classList.add("hidden");
      syncBodyScrollLock();
    }

    function renderMobileAccessories(subFilter = "all") {
      document.querySelectorAll(".acc-chip").forEach(btn => {
        const active = btn.getAttribute("data-acc-filter") === subFilter;
        btn.className = active
          ? "acc-chip px-3 py-1 rounded-full text-xs font-extrabold bg-[#2874f0] text-white whitespace-nowrap"
          : "acc-chip px-3 py-1 rounded-full text-xs font-bold bg-slate-100 text-slate-700 whitespace-nowrap";
      });

      const keywords = {
        charger: ["charger", "cable", "adapter", "usb", "type-c", "type c", "wire"],
        audio: ["earbud", "buds", "airpod", "headphone", "earphone", "neckband", "audio", "tws"],
        case: ["cover", "case", "back cover", "tempered", "glass", "powerbank", "power bank", "holder", "stand"]
      };

      let list = allProducts.filter(p => {
        const cat = (p.category || "").toLowerCase();
        return cat.includes("mobile accessories") || cat.includes("accessories") || cat === "mobile";
      });

      if (subFilter !== "all") {
        const keys = keywords[subFilter] || [];
        list = list.filter(p => {
          const hay = `${p.name || ""} ${p.category || ""} ${p.sku || ""}`.toLowerCase();
          return keys.some(k => hay.includes(k));
        });
      }

      document.getElementById("mobile-acc-count-label").textContent = `${list.length} mobile accessories available`;

      const grid = document.getElementById("mobile-accessories-grid");
      if (!list.length) {
        grid.innerHTML = `
          <div class="col-span-full text-center py-12 space-y-2">
            <p class="text-slate-600 text-sm font-bold">No mobile accessories match this filter right now.</p>
            <button onclick="closeMobileAccessoriesPage(); selectCategory('Mobile Accessories'); document.getElementById('products-grid')?.scrollIntoView({behavior:'smooth'});"
              class="px-4 py-2 rounded-xl bg-[#2874f0] text-white text-xs font-bold">
              View All Catalog Items
            </button>
          </div>
        `;
        return;
      }

      grid.innerHTML = list.map(p => {
        const disc = getProductDiscount(p);
        const effPrice = getEffectiveProductPrice(p);
        return `
          <div class="bg-white border border-slate-200 rounded-xl overflow-hidden flex flex-col justify-between shadow-2xs">
            <div>
              <div class="relative aspect-square bg-slate-100">
                <img src="${p.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" alt="${p.name}" class="w-full h-full object-cover" loading="lazy" />
                ${disc > 0 ? `<span class="absolute top-1.5 left-1.5 bg-[#2874f0] text-white text-[10px] font-extrabold px-2 py-0.5 rounded-md">&darr; ${disc}% OFF</span>` : ""}
              </div>
              <div class="p-2.5">
                <p class="text-[10px] font-bold text-[#2874f0] uppercase">${p.category || "Mobile Accessories"}</p>
                <h4 class="text-xs font-bold line-clamp-2 mt-0.5 text-slate-900">${p.name}</h4>
                <p class="text-[10px] text-slate-400 mt-0.5">${p.size || "-"} &bull; ${p.sku || "-"}</p>
              </div>
            </div>
            <div class="px-2.5 pb-2.5">
              <div class="flex items-baseline gap-1.5 mb-1.5">
                <span class="text-sm font-extrabold text-slate-900">&#8377;${Number(effPrice).toLocaleString("en-IN")}</span>
                ${p.mrp > effPrice ? `<span class="text-[10px] text-slate-400 line-through">&#8377;${Number(p.mrp).toLocaleString("en-IN")}</span>` : ""}
              </div>
              <button onclick="addToCart('${p.id}'); closeMobileAccessoriesPage();" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white text-xs font-bold py-1.5 rounded-lg">
                Add to Cart
              </button>
            </div>
          </div>
        `;
      }).join("");
    }

    function forceHideCheckoutMeta() {
      ["google-map-canvas", "picked-coords-row", "merchant-upi-card", "upi-utr-section", "ebuy-toast", "payment-mode-hint"].forEach((id) => {
        const el = document.getElementById(id);
        if (el) {
          el.classList.add("hidden");
          el.style.setProperty("display", "none", "important");
        }
      });
    }

    function syncBodyScrollLock() {
      const anyOpen = ["auth-modal", "cart-modal", "checkout-modal", "upi-confirm-modal", "orders-modal", "cancel-reason-modal", "invoice-modal", "discount-modal", "mobile-accessories-modal"]
        .some(id => !document.getElementById(id)?.classList.contains("hidden"));
      document.body.classList.toggle("overflow-hidden", anyOpen);
    }

    function resetModalScroll(modalId) {
      const modal = document.getElementById(modalId);
      if (!modal) return;
      const scroller = modal.querySelector(".overflow-y-auto");
      if (scroller) scroller.scrollTop = 0;
      requestAnimationFrame(() => {
        if (scroller) scroller.scrollTop = 0;
      });
    }

    function copyUpiId() {
      const upiId = SUPABASE_CONFIG?.UPI_ID || "8882489089-2@axl";
      navigator.clipboard?.writeText(upiId).catch(() => {});
      showEbuyToast("UPI ID copied: " + upiId);
    }

    window.addEventListener("beforeinstallprompt", (e) => {
      e.preventDefault();
      deferredInstallPrompt = e;
      document.getElementById("install-app-btn")?.classList.remove("hidden");
    });

    window.addEventListener("appinstalled", () => {
      deferredInstallPrompt = null;
      document.getElementById("install-app-btn")?.classList.add("hidden");
    });

    async function installPwaApp() {
      if (!deferredInstallPrompt) return showEbuyToast("Use browser menu -> Install app / Add to Home Screen.");
      deferredInstallPrompt.prompt();
      const { outcome } = await deferredInstallPrompt.userChoice;
      deferredInstallPrompt = null;
      if (outcome === "accepted") document.getElementById("install-app-btn")?.classList.add("hidden");
    }

    if ("serviceWorker" in navigator) {
      window.addEventListener("load", () => {
        navigator.serviceWorker.register("./sw.js").catch((err) => console.error("SW error:", err));
      });
    }

    async function showOfferPush(title, body) {
      if (!("Notification" in window) || Notification.permission !== "granted") return;
      const reg = await navigator.serviceWorker.getRegistration();
      const opts = { body, icon: "https://placehold.co/192x192/2563eb/ffffff?text=eBuy" };
      if (reg?.showNotification) reg.showNotification(title, opts);
      else new Notification(title, opts);
    }

    function showStatus(title, desc) {
      const box = document.getElementById("status-box");
      box.classList.remove("hidden");
      document.getElementById("status-title").textContent = title;
      document.getElementById("status-desc").textContent = desc;
    }

    function hideStatus() {
      document.getElementById("status-box").classList.add("hidden");
    }

    function generateRandomOrderNumber() {
      return `EBUY-${Math.floor(100000 + Math.random() * 900000)}`;
    }

    function syncAddressHeader() {
      const el = document.getElementById("header-address-label");
      if (!el) return;
      el.textContent = savedCustomer?.address
        ? `${savedCustomer.address}${savedCustomer.pincode ? " - " + savedCustomer.pincode : ""}`
        : "Pick delivery location...";
    }

    function updateCarouselDots() {
      const el = document.getElementById("promo-carousel");
      const dots = document.querySelectorAll("#carousel-dots span");
      if (!el || !dots.length) return;
      const idx = el.scrollLeft > el.clientWidth * 0.35 ? 1 : 0;
      dots.forEach((d, i) => {
        d.className = i === idx
          ? "w-8 h-1.5 rounded-full bg-slate-800 transition-all"
          : "w-1.5 h-1.5 rounded-full bg-slate-300 transition-all";
      });
    }

    async function initStore() {
      updateCartUI();
      syncAddressHeader();
      renderSpotlight();
      forceHideCheckoutMeta();
      await loadSyncedStoreCouponsAndFees(null);
      syncCouponChipsUi();
      syncGiftVoucherButton();

      const gstEl = document.getElementById("checkout-gstin-label");
      if (gstEl && typeof SUPABASE_CONFIG !== "undefined" && SUPABASE_CONFIG.GSTIN) {
        gstEl.textContent = SUPABASE_CONFIG.GSTIN;
      }

      const supabaseUrl = (typeof SUPABASE_CONFIG !== "undefined" && SUPABASE_CONFIG.URL) || SUPABASE_FALLBACK_URL;
      const supabaseKey = (typeof SUPABASE_CONFIG !== "undefined" && SUPABASE_CONFIG.ANON_KEY) || SUPABASE_FALLBACK_KEY;

      if (!supabaseUrl || supabaseUrl.includes("YOUR_PROJECT_ID")) {
        return showStatus("Supabase setup pending.", "Add URL & Anon Key in config.js");
      }

      db = window.supabase.createClient(supabaseUrl, supabaseKey, {
        auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
      });

      loadSyncedStoreCouponsAndFees(db).then(() => {
        syncCouponChipsUi();
        refreshCheckoutPriceSummary();
      });

      const cached = readProductsCache();
      const hasFreshCache = cached && (Date.now() - cached.ts < PRODUCTS_CACHE_TTL_MS);
      if (cached) {
        allProducts = cached.data;
        renderCategories();
        renderSpotlight();
        applyProductFilters();
      }

      const sessionPromise = db.auth.getSession().then(({ data: { session } }) => {
        handleSessionUpdate(session?.user || null);
      }).catch(() => {});

      db.auth.onAuthStateChange((_event, session) => {
        handleSessionUpdate(session?.user || null);
      });

      if (typeof SUPABASE_CONFIG !== "undefined" && SUPABASE_CONFIG.EMAILJS_PUBLIC_KEY) {
        const initEmailJs = () => {
          if (typeof emailjs !== "undefined") {
            emailjs.init({ publicKey: SUPABASE_CONFIG.EMAILJS_PUBLIC_KEY });
          }
        };
        if (typeof emailjs !== "undefined") initEmailJs();
        else window.addEventListener("load", initEmailJs, { once: true });
      }

      if (!hasFreshCache) {
        await Promise.all([sessionPromise, loadProducts(!cached)]);
      } else {
        loadProducts(false);
      }
    }

    function handleSessionUpdate(user) {
      currentUser = user;
      if (user?.email) {
        const metaName = user.user_metadata?.full_name || user.user_metadata?.name || "";
        const metaPhone = user.user_metadata?.phone || "";
        savedCustomer = {
          ...(savedCustomer || {}),
          email: user.email,
          name: (savedCustomer?.name && savedCustomer.name.trim()) || metaName || savedCustomer?.name || "",
          phone: (savedCustomer?.phone && savedCustomer.phone.trim()) || metaPhone || savedCustomer?.phone || ""
        };
        localStorage.setItem("ebuy_customer_profile", JSON.stringify(savedCustomer));
      }

      const authBtn = document.getElementById("auth-btn");
      const logoutBtn = document.getElementById("header-logout-btn");
      const activeEmail = currentUser?.email || savedCustomer?.email || "";
      const metaName = currentUser?.user_metadata?.full_name || currentUser?.user_metadata?.name || "";
      const customerName =
        (savedCustomer?.name && savedCustomer.name.trim()) ||
        (metaName && metaName.trim()) ||
        (activeEmail ? activeEmail.split("@")[0] : "");

      if (activeEmail) {
        if (authBtn) {
          authBtn.textContent = (customerName || activeEmail).split(/\s+/)[0];
          authBtn.title = `${customerName || activeEmail} (${activeEmail})`;
        }
        logoutBtn?.classList.remove("hidden");
      } else {
        if (authBtn) {
          authBtn.textContent = "Login";
          authBtn.title = "Login";
        }
        logoutBtn?.classList.add("hidden");
      }
      syncCouponChipsUi();
    }

    function openAuthModal() {
      if (savedCustomer) {
        if (savedCustomer.name) document.getElementById("auth-name").value = savedCustomer.name;
        if (savedCustomer.phone) document.getElementById("auth-phone").value = savedCustomer.phone;
        if (savedCustomer.email) document.getElementById("auth-email").value = savedCustomer.email;
      }
      document.getElementById("auth-modal").classList.remove("hidden");
      resetModalScroll("auth-modal");
      syncBodyScrollLock();
    }
    function closeAuthModal() {
      document.getElementById("auth-modal").classList.add("hidden");
      syncBodyScrollLock();
    }
    function backToOtpStep1() {
      document.getElementById("otp-step-2").classList.add("hidden");
      document.getElementById("otp-step-1").classList.remove("hidden");
    }

    function startOtpCooldown(seconds = 30) {
      const resendBtn = document.getElementById("resend-otp-btn");
      if (!resendBtn) return;
      clearInterval(otpCooldownTimer);
      let left = seconds;
      resendBtn.disabled = true;
      resendBtn.textContent = `Resend in ${left}s`;

      otpCooldownTimer = setInterval(() => {
        left -= 1;
        if (left <= 0) {
          clearInterval(otpCooldownTimer);
          resendBtn.disabled = false;
          resendBtn.textContent = "Resend OTP";
        } else {
          resendBtn.textContent = `Resend in ${left}s`;
        }
      }, 1000);
    }

    async function sendEmailOtp() {
      if (!db) return showEbuyToast("Supabase is not initialized.", "error");
      const email = document.getElementById("auth-email").value.trim().toLowerCase();
      const name = document.getElementById("auth-name").value.trim();
      const phone = document.getElementById("auth-phone").value.trim();
      const sendBtn = document.getElementById("send-otp-btn");
      const resendBtn = document.getElementById("resend-otp-btn");

      if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
        return showEbuyToast("Please enter a valid email address.", "error");
      }

      pendingOtpEmail = email;
      pendingOtpMeta = { name, phone };

      if (sendBtn) { sendBtn.disabled = true; sendBtn.textContent = "Sending..."; }
      if (resendBtn) { resendBtn.disabled = true; resendBtn.textContent = "Sending..."; }

      try {
        const { error } = await db.auth.signInWithOtp({
          email,
          options: {
            shouldCreateUser: true,
            data: { full_name: name || email.split("@")[0], phone }
          }
        });
        if (error) throw error;

        document.getElementById("otp-sent-email").textContent = email;
        document.getElementById("auth-otp").value = "";
        document.getElementById("otp-step-1").classList.add("hidden");
        document.getElementById("otp-step-2").classList.remove("hidden");
        document.getElementById("auth-otp").focus();
        startOtpCooldown(30);
      } catch (e) {
        showEbuyToast("OTP Mail Error: " + (e?.message || "Failed to send OTP"), "error");
        if (resendBtn) { resendBtn.disabled = false; resendBtn.textContent = "Resend OTP"; }
      } finally {
        if (sendBtn) { sendBtn.disabled = false; sendBtn.textContent = "Send Login OTP to Email"; }
      }
    }

    async function verifyEmailOtp() {
      if (!db) return showEbuyToast("Supabase is not initialized.", "error");
      const email = (document.getElementById("auth-email").value.trim().toLowerCase() || pendingOtpEmail);
      const token = document.getElementById("auth-otp").value.trim().replace(/\D/g, "").slice(0, 6);
      const btn = document.getElementById("verify-otp-btn");

      if (!email) return showEbuyToast("Please send the OTP first.", "error");
      if (token.length !== 6) return showEbuyToast("Please enter the 6-digit OTP.", "error");

      if (btn) { btn.disabled = true; btn.textContent = "Verifying..."; }
      try {
        const { data, error } = await db.auth.verifyOtp({
          email,
          token,
          type: "email"
        });
        if (error) throw error;

        clearInterval(otpCooldownTimer);
        const resolvedName = pendingOtpMeta.name || savedCustomer?.name || email.split("@")[0];
        const resolvedPhone = pendingOtpMeta.phone || savedCustomer?.phone || "";
        savedCustomer = {
          ...(savedCustomer || {}),
          name: resolvedName,
          phone: resolvedPhone,
          email
        };
        localStorage.setItem("ebuy_customer_profile", JSON.stringify(savedCustomer));

        if (data?.user && resolvedName) {
          await db.from("profiles")
            .upsert({ id: data.user.id, email: data.user.email, full_name: resolvedName, phone: resolvedPhone }, { onConflict: "id" })
            .then(() => {});
        }

        handleSessionUpdate(data?.user || { email, user_metadata: { full_name: resolvedName } });
        document.getElementById("auth-otp").value = "";
        backToOtpStep1();
        closeAuthModal();
      } catch (e) {
        showEbuyToast("OTP Verify Error: " + (e?.message || "Invalid or expired OTP"), "error");
      } finally {
        if (btn) { btn.disabled = false; btn.textContent = "Verify OTP & Login"; }
      }
    }

    async function logoutUser() {
      clearInterval(otpCooldownTimer);
      if (db) {
        await db.auth.signOut().catch(() => {});
      }
      currentUser = null;
      savedCustomer = null;
      pendingOtpEmail = "";
      pendingOtpMeta = { name: "", phone: "" };
      cachedOrdersList = [];
      localStorage.removeItem("ebuy_customer_profile");
      localStorage.removeItem("ebuy_otp_session");
      sessionStorage.removeItem("ebuy_pending_otp");
      const ordersBody = document.getElementById("orders-modal-body");
      if (ordersBody) ordersBody.innerHTML = "";
      handleSessionUpdate(null);
      syncAddressHeader();
    }

    async function loadProducts(showLoadingBanner = true) {
      if (showLoadingBanner) showStatus("Loading products...", "Fetching catalog...");
      const { data, error } = await db.from("products").select("*").eq("in_stock", true).order("created_at", { ascending: false });
      if (error) return showStatus("Error", error.message);
      allProducts = data || [];
      writeProductsCache(allProducts);
      hideStatus();
      renderCategories();
      renderSpotlight();
      applyProductFilters();
      maybeNotifyHeavyDiscounts();
    }

    async function maybeNotifyHeavyDiscounts() {
      const heavy = allProducts
        .map(p => ({ ...p, _disc: getProductDiscount(p) }))
        .filter(p => p._disc >= 50)
        .sort((a, b) => b._disc - a._disc);
      if (!heavy.length) return;

      const sig = heavy.slice(0, 6).map(p => `${p.id}:${p._disc}`).join("|");
      const prev = readJsonSafe(HEAVY_DEAL_ALERT_KEY, null);
      const now = Date.now();
      if (prev && prev.sig === sig && (now - (prev.at || 0)) < 10 * 60 * 1000) return;
      localStorage.setItem(HEAVY_DEAL_ALERT_KEY, JSON.stringify({ sig, at: now }));

      const topCard = buildHeavyDiscountDigestCards()[0];
      showHeavyDiscountStack(5000);
      if ("Notification" in window && Notification.permission === "granted") {
        showOfferPush(`${topCard.headline} • Shop Now`, topCard.subline);
      }
    }

    function renderCategories() {
      const cats = ["All", ...new Set(allProducts.map(p => p.category || "General"))];
      document.getElementById("category-list").innerHTML = cats.map((cat, idx) => {
        const active = selectedCategory === cat;
        const label = cat === "All" ? "For You" : cat;
        return `
          <button onclick="selectCategory('${cat.replace(/'/g, "\\'")}')"
            class="flex flex-col items-center min-w-[68px] pb-1.5 border-b-2 ${active ? "border-[#2874f0] text-[#2874f0]" : "border-transparent text-slate-700"}">
            <span class="w-11 h-11 rounded-2xl ${idx === 0 ? "bg-gradient-to-b from-[#dceeff] to-white" : "bg-transparent"} flex items-center justify-center">${CATEGORY_ICONS[cat] || DEFAULT_CATEGORY_ICON}</span>
            <span class="text-[11px] font-bold mt-1 whitespace-nowrap">${label}</span>
          </button>
        `;
      }).join("");
    }

    function selectCategory(cat) {
      selectedCategory = cat;
      renderCategories();
      applyProductFilters();
    }

    function renderSpotlight() {
      const fallback = [
        { id: "", name: "Appliance Parts...", price: "Deals for you", discount_percent: 81, image_url: "https://placehold.co/300x300/f1f5f9/0f172a?text=Deals" },
        { id: "", name: "Washing Machine", price: 18990, discount_percent: 47, image_url: "https://placehold.co/300x300/f1f5f9/0f172a?text=Washer" },
        { id: "", name: "Physical Game", price: 3175, discount_percent: 30, image_url: "https://placehold.co/300x300/f1f5f9/0f172a?text=Game" }
      ];
      const source = allProducts.length
        ? [...allProducts].sort((a, b) => getProductDiscount(b) - getProductDiscount(a)).slice(0, 6)
        : fallback;

      document.getElementById("spotlight-row").innerHTML = source.map(p => {
        const disc = getProductDiscount(p);
        const effPrice = p.id ? getEffectiveProductPrice(p) : p.price;
        const priceText = typeof effPrice === "number" ? `₹${effPrice.toLocaleString("en-IN")}` : effPrice;
        return `
          <div ${p.id ? `onclick="addToCart('${p.id}')"` : ""} class="min-w-[122px] max-w-[122px] bg-white text-slate-900 rounded-xl p-1.5 cursor-pointer shrink-0 shadow-xs">
            <div class="relative aspect-square rounded-lg overflow-hidden bg-slate-100">
              <img src="${p.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" alt="${p.name}" class="w-full h-full object-cover" />
              ${disc > 0 ? `<span class="absolute top-1.5 left-1.5 bg-[#2874f0] text-white text-[10px] font-extrabold px-1.5 py-0.5 rounded">&darr;${disc}%</span>` : ""}
            </div>
            <p class="text-[11px] font-semibold text-slate-600 truncate mt-1.5 px-0.5">${p.name}</p>
            <p class="text-xs font-extrabold text-slate-900 px-0.5 pb-0.5">${priceText}</p>
          </div>
        `;
      }).join("");
    }

    function applyProductFilters() {
      const q = (document.getElementById("search-input")?.value || "").trim().toLowerCase();
      const sortVal = document.getElementById("sort-select")?.value || "newest";
      let list = allProducts.filter(p => {
        const catOk = selectedCategory === "All" || (p.category || "General") === selectedCategory;
        const qOk = !q || (p.name || "").toLowerCase().includes(q) || (p.sku || "").toLowerCase().includes(q) || (p.category || "").toLowerCase().includes(q);
        return catOk && qOk;
      });
      if (sortVal === "price-low") list.sort((a, b) => getEffectiveProductPrice(a) - getEffectiveProductPrice(b));
      else if (sortVal === "price-high") list.sort((a, b) => getEffectiveProductPrice(b) - getEffectiveProductPrice(a));
      else if (sortVal === "discount") list.sort((a, b) => getProductDiscount(b) - getProductDiscount(a));

      document.getElementById("active-section-title").textContent = selectedCategory === "All" ? "All Categories" : selectedCategory;
      document.getElementById("product-count-badge").textContent = `${list.length} items`;
      document.getElementById("products-grid").innerHTML = list.map(p => {
        const disc = getProductDiscount(p);
        const merch = getAdminProductMerch(p);
        const effPrice = getEffectiveProductPrice(p);
        const strikeMrp = merch.special_discount > 0 ? Math.max(Number(p.mrp || 0), Number(p.price || 0)) : Number(p.mrp || 0);
        return `
          <div class="border border-slate-200 rounded-xl overflow-hidden flex flex-col justify-between bg-white">
            <div>
              <div class="relative aspect-square bg-slate-100">
                <img src="${p.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" class="w-full h-full object-cover" loading="lazy" />
                ${disc > 0 ? `<span class="absolute top-1.5 left-1.5 bg-emerald-600 text-white text-[10px] font-extrabold px-2 py-0.5 rounded">${disc}% OFF</span>` : ""}
                ${merch.best_seller ? `<span class="absolute top-1.5 right-1.5 bg-indigo-600 text-white text-[9px] font-extrabold px-1.5 py-0.5 rounded">BEST SELLER</span>` : ""}
              </div>
              <div class="p-2.5">
                <div class="flex items-center justify-between gap-1">
                  <p class="text-[10px] font-bold text-[#2874f0] uppercase">${p.category || "General"}</p>
                  ${merch.admin_rating > 0 ? `<span class="text-[10px] font-extrabold text-amber-700">&#9733; ${merch.admin_rating}</span>` : ""}
                </div>
                <h3 class="text-xs font-bold line-clamp-2 mt-0.5">${p.name}</h3>
                <p class="text-[10px] text-slate-400 mt-0.5">${p.size || "-"} &bull; ${p.sku || "-"}</p>
                ${merch.admin_comment ? `<p class="text-[10px] text-amber-900 bg-amber-50 border border-amber-200 rounded px-1.5 py-0.5 mt-1 line-clamp-1">${merch.admin_comment.replace(/</g, "&lt;")}</p>` : ""}
              </div>
            </div>
            <div class="px-2.5 pb-2.5">
              <div class="flex items-baseline gap-1.5 mb-1.5">
                <span class="text-sm font-extrabold">&#8377;${effPrice}</span>
                ${strikeMrp > effPrice ? `<span class="text-[10px] text-slate-400 line-through">&#8377;${strikeMrp}</span>` : ""}
              </div>
              <button onclick="addToCart('${p.id}')" class="w-full bg-[#2874f0] hover:bg-blue-700 text-white text-xs font-bold py-1.5 rounded-lg">Add to Cart</button>
            </div>
          </div>
        `;
      }).join("");
    }

    function addToCart(id) {
      const p = allProducts.find(x => x.id === id);
      if (!p) return;
      const effPrice = getEffectiveProductPrice(p);
      const found = cart.find(i => i.id === id);
      if (found) found.qty += 1;
      else cart.push({
        id: p.id, name: p.name, price: Number(effPrice), mrp: Number(p.mrp || p.price),
        uan_code: p.uan_code || p.ean || p.barcode || "", sku: p.sku || "", article: p.article || p.article_code || "",
        size: p.size || "", image_url: p.image_url, qty: 1
      });
      saveCart();
      toggleCart(true);
    }

    function changeQty(id, d) {
      const item = cart.find(i => i.id === id);
      if (!item) return;
      item.qty += d;
      if (item.qty <= 0) cart = cart.filter(i => i.id !== id);
      saveCart();
    }

    function saveCart() {
      localStorage.setItem("ebuy_cart", JSON.stringify(cart));
      updateCartUI();
      refreshCheckoutPriceSummary();
    }

    function updateCartUI() {
      document.getElementById("cart-count").textContent = cart.reduce((s, i) => s + i.qty, 0);
      const box = document.getElementById("cart-items");
      const footer = document.getElementById("cart-footer");
      if (!cart.length) {
        box.innerHTML = `<p class="text-center text-slate-400 py-12 text-sm">Cart is empty.</p>`;
        footer.classList.add("hidden");
        return;
      }
      footer.classList.remove("hidden");
      box.innerHTML = cart.map(i => `
        <div class="flex items-center gap-3 border rounded-xl p-2.5">
          <img src="${i.image_url || FALLBACK_IMG}" onerror="this.onerror=null;this.src='${FALLBACK_IMG}';" class="w-14 h-14 rounded-lg object-cover" />
          <div class="flex-1 min-w-0">
            <p class="font-bold text-sm truncate">${i.name}</p>
            <p class="text-xs font-bold">&#8377;${i.price} &times; ${i.qty}</p>
          </div>
          <div class="flex items-center gap-1">
            <button onclick="changeQty('${i.id}',-1)" class="w-7 h-7 bg-slate-100 rounded-lg font-bold">-</button>
            <span class="text-sm font-bold w-5 text-center">${i.qty}</span>
            <button onclick="changeQty('${i.id}',1)" class="w-7 h-7 bg-slate-100 rounded-lg font-bold">+</button>
          </div>
        </div>
      `).join("");
      document.getElementById("cart-total").textContent = `₹${cart.reduce((s, i) => s + i.price * i.qty, 0)}`;
    }

    function toggleCart(open) {
      document.getElementById("cart-modal").classList.toggle("hidden", !open);
      syncBodyScrollLock();
    }

    function renderLeafletMap(_lat, _lng) {
      forceHideCheckoutMeta();
    }

    function initLeafletMapPicker() {
      const c = pickedLatLng || { lat: 28.6139, lng: 77.2090 };
      setPickedLocation(c.lat, c.lng, false);
    }

    async function searchMapPlace() {
      const q = document.getElementById("map-search-input").value.trim();
      if (!q) return;
      const res = await fetch(`https://nominatim.openstreetmap.org/search?format=json&limit=1&q=${encodeURIComponent(q)}`);
      const rows = await res.json();
      if (!rows?.length) return;
      await setPickedLocation(parseFloat(rows[0].lat), parseFloat(rows[0].lon), true);
      if (!document.getElementById("cust-address").value.trim()) {
        document.getElementById("cust-address").value = rows[0].display_name;
      }
      autoSaveProfileFromCheckout();
    }

    async function reverseGeocodeCoords(lat, lng) {
      try {
        const res = await fetch(
          `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lng}`,
          { headers: { "Accept": "application/json" } }
        );
        if (res.ok) {
          const d = await res.json();
          const a = d?.address || {};
          const city = a.city || a.town || a.village || a.county || a.state_district || "";
          const pincode = String(a.postcode || "").replace(/\D/g, "").slice(0, 6);
          const line = [
            a.house_number,
            a.road || a.neighbourhood || a.suburb,
            city,
            a.state
          ].filter(Boolean).join(", ") || d?.display_name || "";
          if (line || city || pincode) return { address: line, city, pincode };
        }
      } catch (_e) {}

      try {
        const res = await fetch(
          `https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${lat}&longitude=${lng}&localityLanguage=en`
        );
        if (res.ok) {
          const d = await res.json();
          const city = d.city || d.locality || d.principalSubdivision || "";
          const pincode = String(d.postcode || "").replace(/\D/g, "").slice(0, 6);
          const parts = [d.locality, d.city, d.principalSubdivision].filter(Boolean);
          return { address: parts.join(", "), city, pincode };
        }
      } catch (_e) {}

      return null;
    }

    async function fallbackLocationByIp() {
      try {
        const res = await fetch("https://ipapi.co/json/");
        if (res.ok) {
          const d = await res.json();
          const city = d.city || d.region || "";
          const pincode = String(d.postal || "").replace(/\D/g, "").slice(0, 6);
          const address = [d.city, d.region, d.country_name].filter(Boolean).join(", ");
          if (address || city || pincode) {
            return {
              lat: Number(d.latitude) || 28.6139,
              lng: Number(d.longitude) || 77.2090,
              address,
              city,
              pincode
            };
          }
        }
      } catch (_e) {}

      try {
        const res = await fetch("https://ipwho.is/");
        if (res.ok) {
          const d = await res.json();
          if (d?.success) {
            const city = d.city || d.region || "";
            const pincode = String(d.postal || "").replace(/\D/g, "").slice(0, 6);
            const address = [d.city, d.region, d.country].filter(Boolean).join(", ");
            return {
              lat: Number(d.latitude) || 28.6139,
              lng: Number(d.longitude) || 77.2090,
              address,
              city,
              pincode
            };
          }
        }
      } catch (_e) {}

      return null;
    }

    function applyLocationFields({ address, city, pincode }) {
      const addrEl = document.getElementById("cust-address");
      const cityEl = document.getElementById("cust-city");
      const pinEl = document.getElementById("cust-pincode");
      if (address && addrEl) { addrEl.value = address; addrEl.classList.remove("field-missing-focus"); }
      if (city && cityEl) { cityEl.value = city; cityEl.classList.remove("field-missing-focus"); }
      if (pincode && pinEl) { pinEl.value = pincode; pinEl.classList.remove("field-missing-focus"); }
      currentExactLocation = [address, city, pincode ? `- ${pincode}` : ""]
        .filter(Boolean)
        .join(", ")
        .replace(", - ", " - ");
      autoSaveProfileFromCheckout();
    }

    async function setPickedLocation(lat, lng, rev) {
      pickedLatLng = { lat: Number(lat.toFixed(6)), lng: Number(lng.toFixed(6)) };
      renderLeafletMap(pickedLatLng.lat, pickedLatLng.lng);

      const coordsEl = document.getElementById("picked-coords-label");
      if (coordsEl) coordsEl.textContent = `${pickedLatLng.lat}, ${pickedLatLng.lng}`;
      const linkWrap = document.getElementById("picked-map-link-wrap");
      if (linkWrap) {
        linkWrap.innerHTML = `<a target="_blank" href="https://www.openstreetmap.org/?mlat=${pickedLatLng.lat}&mlon=${pickedLatLng.lng}#map=16/${pickedLatLng.lat}/${pickedLatLng.lng}" class="text-[#2874f0] font-bold underline">Map</a>`;
      }
      forceHideCheckoutMeta();

      if (!rev) return;

      const geo = await reverseGeocodeCoords(pickedLatLng.lat, pickedLatLng.lng);
      if (geo) {
        applyLocationFields(geo);
      } else {
        const addrEl = document.getElementById("cust-address");
        currentExactLocation = addrEl?.value?.trim() || "";
      }
    }

    async function useCurrentGpsOnMap() {
      const btn = document.querySelector('button[onclick="useCurrentGpsOnMap()"]');
      const prevText = btn ? btn.textContent : "";
      if (btn) {
        btn.disabled = true;
        btn.textContent = "Locating...";
      }

      const done = () => {
        if (btn) {
          btn.disabled = false;
          btn.textContent = prevText || "Use Current GPS";
        }
      };

      const runIpFallback = async () => {
        const ipLoc = await fallbackLocationByIp();
        if (ipLoc) {
          pickedLatLng = { lat: ipLoc.lat, lng: ipLoc.lng };
          applyLocationFields(ipLoc);
          return true;
        }
        document.getElementById("map-search-input")?.focus();
        return false;
      };

      if (!navigator.geolocation) {
        await runIpFallback();
        done();
        return;
      }

      navigator.geolocation.getCurrentPosition(
        async (pos) => {
          try {
            await setPickedLocation(pos.coords.latitude, pos.coords.longitude, true);
          } finally {
            done();
          }
        },
        async () => {
          try {
            await runIpFallback();
          } finally {
            done();
          }
        },
        { enableHighAccuracy: true, timeout: 10000, maximumAge: 60000 }
      );
    }

    function syncCheckoutSubmitGate() {
      const method = document.getElementById("cust-payment").value;
      const btn = document.getElementById("place-order-btn");
      const badge = document.getElementById("payment-mode-indicator");
      const hint = document.getElementById("payment-mode-hint");
      const card = document.getElementById("payment-method-card");

      if (hint) {
        hint.textContent = "";
        hint.classList.add("hidden");
        hint.style.setProperty("display", "none", "important");
      }

      if (!method) {
        if (btn) {
          btn.disabled = false;
          btn.textContent = "Select Payment Mode to Continue";
        }
        if (badge) {
          badge.textContent = "REQUIRED";
          badge.className = "px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-extrabold tracking-wide shadow-2xs shrink-0";
        }
        return;
      }

      card?.classList.remove("payment-mode-alert", "ring-2", "ring-rose-400", "ring-amber-400");
      if (badge) {
        badge.textContent = method === "UPI" ? "INSTANT UPI" : "COD SELECTED";
        badge.className = method === "UPI"
          ? "px-2 py-0.5 rounded-full bg-[#ffe500] text-slate-950 text-[10px] font-extrabold tracking-wide shadow-2xs shrink-0"
          : "px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-800 text-[10px] font-extrabold tracking-wide shadow-2xs shrink-0";
      }
      if (btn) {
        btn.disabled = false;
        btn.textContent = method === "UPI" ? "Place UPI Order" : "Place COD Order";
      }
    }

    function openCheckout() {
      toggleCart(false);
      if (savedCustomer) {
        ["name", "email", "phone", "house", "street", "nearby", "address", "city", "pincode"].forEach(k => {
          const el = document.getElementById("cust-" + k);
          if (el && savedCustomer[k]) el.value = savedCustomer[k];
        });
      }
      document.getElementById("checkout-form")?.querySelectorAll(".field-missing-focus").forEach(n => n.classList.remove("field-missing-focus"));
      document.getElementById("cust-payment").value = "";
      document.getElementById("payment-method-card")?.classList.remove("payment-mode-alert", "ring-2", "ring-rose-400", "ring-amber-400");
      document.getElementById("upi-ref-input").value = "";
      upiVerifiedPaid = false;
      verifiedUpiRef = "";
      const b = document.getElementById("upi-status-badge");
      if (b) { b.textContent = "Pending"; b.className = "px-2.5 py-1 rounded-full bg-amber-100 text-amber-800 font-extrabold text-[10px] shrink-0"; }
      loadSyncedStoreCouponsAndFees(db).then(() => {
        syncCouponChipsUi();
        refreshCheckoutPriceSummary();
      });
      syncGiftVoucherButton();
      toggleGiftVoucherPanel(Boolean(appliedGiftVoucher));
      const pricing = computeCheckoutPricing();
      const upiId = SUPABASE_CONFIG.UPI_ID || "store@upi";
      document.getElementById("upi-pay-amount").textContent = `₹${pricing.totalAmount.toLocaleString("en-IN")}`;
      document.getElementById("store-upi-display").textContent = upiId;
      document.getElementById("upi-intent-link").href = `upi://pay?pa=${encodeURIComponent(upiId)}&pn=${encodeURIComponent(SUPABASE_CONFIG.UPI_NAME || "eBuy.in")}&am=${pricing.totalAmount}&cu=INR`;
      syncCouponChipsUi();
      refreshCheckoutPriceSummary();
      toggleUpiBox();
      forceHideCheckoutMeta();
      document.getElementById("checkout-modal").classList.remove("hidden");
      syncBodyScrollLock();
      initLeafletMapPicker();
      resetModalScroll("checkout-modal");
    }

    function closeCheckout() {
      document.getElementById("checkout-modal").classList.add("hidden");
      syncBodyScrollLock();
    }

    function toggleUpiBox() {
      const isUpi = document.getElementById("cust-payment").value === "UPI";
      document.getElementById("upi-box").classList.toggle("hidden", !isUpi);
      forceHideCheckoutMeta();
      refreshCheckoutPriceSummary();
      syncCheckoutSubmitGate();
    }

    function onUpiRefInput() {
      const current = document.getElementById("upi-ref-input").value.replace(/\D/g, "").slice(0, 12);
      document.getElementById("upi-ref-input").value = current;
      if (upiVerifiedPaid && current !== verifiedUpiRef) {
        upiVerifiedPaid = false;
        const b = document.getElementById("upi-status-badge");
        if (b) { b.textContent = "Pending"; b.className = "px-2.5 py-1 rounded-full bg-amber-100 text-amber-800 font-extrabold text-[10px] shrink-0"; }
      }
      syncCheckoutSubmitGate();
    }

    function checkUpiPaymentStatus() {
      const utr = document.getElementById("upi-ref-input").value.replace(/\D/g, "");
      if (!/^\d{12}$/.test(utr)) {
        upiVerifiedPaid = false;
        syncCheckoutSubmitGate();
        return showEbuyToast("Please enter a valid 12-digit UPI UTR.", "error");
      }
      upiVerifiedPaid = true;
      verifiedUpiRef = utr;
      const b = document.getElementById("upi-status-badge");
      b.textContent = "Paid (Verified)";
      b.className = "px-2.5 py-1 rounded-full bg-emerald-100 text-emerald-800 font-extrabold text-[10px] shrink-0";
      syncCheckoutSubmitGate();
    }

    function computeInvoiceBreakdown(orderObj) {
      const items = orderObj.items || [];
      const mrpSubtotal = items.reduce((s, i) => s + Number(i.mrp || i.price || 0) * Number(i.qty || 1), 0);
      const itemsSubtotal = items.reduce((s, i) => s + Number(i.price || 0) * Number(i.qty || 1), 0);
      const netAmount = Number(orderObj.total_amount || itemsSubtotal);
      const discountAmt = Math.max(0, mrpSubtotal - itemsSubtotal);
      const fees = { ...FALLBACK_STORE_FEES, ...(syncedStoreFees || {}) };
      const platformFee = Math.max(0, Math.round(netAmount - itemsSubtotal + Number(orderObj.coupon_discount || 0) + Number(orderObj.gift_voucher_discount || 0)));
      const gstRate = Number(fees.gst_rate ?? 18);
      const taxableAmt = Math.round((netAmount / (1 + gstRate / 100)) * 100) / 100;
      const totalGst = Math.max(0, Math.round((netAmount - taxableAmt) * 100) / 100);
      const halfGst = Math.round((totalGst / 2) * 100) / 100;
      const totalSavings = discountAmt + Number(orderObj.coupon_discount || 0) + Number(orderObj.gift_voucher_discount || 0);
      const hasOffer = totalSavings > 0 || Boolean(orderObj.coupon_code) || Boolean(orderObj.gift_voucher_code);
      const offerParts = [
        orderObj.coupon_code ? `Coupon ${orderObj.coupon_code}` : "",
        orderObj.gift_voucher_code ? `Voucher ${orderObj.gift_voucher_code}` : ""
      ].filter(Boolean);

      return {
        mrpSubtotal,
        itemsSubtotal,
        platformFee,
        netAmount,
        discountAmt,
        totalSavings,
        gstRate,
        gstHalf: gstRate / 2,
        taxableAmt,
        cgstAmt: halfGst,
        sgstAmt: Math.round((totalGst - halfGst) * 100) / 100,
        totalGst,
        hasOffer,
        offerName: offerParts.length ? offerParts.join(" + ") : (hasOffer ? "Offer Applied: eBuy Instant Deal" : "No Coupon Applied"),
        savedLabel: hasOffer ? `You Saved &#8377;${totalSavings.toLocaleString("en-IN")}` : "Saved &#8377;0",
        gstin: SUPABASE_CONFIG.GSTIN || "07AABCE1234F1Z5"
      };
    }

    async function sendEmailInvoiceToCustomer(orderObj) {
      const invoiceTemplateId = SUPABASE_CONFIG?.EMAILJS_TEMPLATE_ID || "template_1zjlrpo";
      if (typeof emailjs === "undefined" || !SUPABASE_CONFIG?.EMAILJS_PUBLIC_KEY || !SUPABASE_CONFIG?.EMAILJS_SERVICE_ID || !invoiceTemplateId) {
        return { sent: false, reason: "EmailJS config missing" };
      }
      const items = orderObj.items || [];
      const b = computeInvoiceBreakdown(orderObj);
      const itemsHtml = items.map((i, idx) => {
        const resolvedImg = resolveInvoiceItemImage(i);
        const imgSrc = resolvedImg && /^https?:\/\//i.test(resolvedImg) ? resolvedImg : "https://placehold.co/120x120/e2e8f0/475569?text=eBuy";
        const itemMrp = Number(i.mrp || i.price || 0);
        const itemPrice = Number(i.price || 0);
        const itemDisc = itemMrp > itemPrice ? Math.round(((itemMrp - itemPrice) / itemMrp) * 100) : 0;
        const sizeLabel = getItemSize(i, idx);
        const articleCode = getItemArticleCode(i, idx);
        const uanCode = getItemUanCode(i, idx);
        return `<table width="100%" cellpadding="0" cellspacing="0" style="border-bottom:1px solid #e2e8f0;padding:8px 0;"><tr><td width="72" valign="middle" style="padding-right:10px;"><img src="${imgSrc}" alt="${i.name}" width="64" height="64" style="display:block;width:64px;height:64px;object-fit:cover;border-radius:8px;border:1px solid #e2e8f0;" /></td><td valign="middle" style="font-size:12px;line-height:1.45;color:#0f172a;"><strong>${i.name}</strong>${itemDisc > 0 ? ` <span style="background:#dcfce7;color:#15803d;font-size:10px;font-weight:800;padding:1px 6px;border-radius:999px;">${itemDisc}% OFF</span>` : ""}<br/><span style="color:#64748b;">Article: ${articleCode} &bull; UAN: ${uanCode} &bull; Size: ${sizeLabel} &bull; Qty: ${i.qty}</span><br/><span>&#8377;${itemPrice}${itemMrp > itemPrice ? ` <s style="color:#94a3b8;">&#8377;${itemMrp}</s>` : ""} &times; ${i.qty} = <strong>&#8377;${itemPrice * i.qty}</strong></span></td></tr></table>`;
      }).join("");

      const expectedDeliveryLabel = formatExpectedDeliveryLabel(orderObj);
      const params = {
        to_email: orderObj.customer_email,
        reply_to: orderObj.customer_email,
        customer_name: orderObj.customer_name,
        customer_phone: orderObj.phone || "N/A",
        customer_email: orderObj.customer_email,
        brand_name: SUPABASE_CONFIG.STORE_NAME || "eBuy.in",
        gstin_number: b.gstin,
        order_number: orderObj.order_number,
        offer_name: b.offerName,
        gift_voucher_code: orderObj.gift_voucher_code || "N/A",
        gift_voucher_discount: orderObj.gift_voucher_discount ? `₹${Number(orderObj.gift_voucher_discount).toLocaleString("en-IN")}` : "₹0",
        expected_delivery: expectedDeliveryLabel,
        subtotal_amount: `₹${b.mrpSubtotal.toLocaleString("en-IN")}`,
        discount_amount: `₹${b.discountAmt.toLocaleString("en-IN")}`,
        taxable_amount: `₹${b.taxableAmt.toLocaleString("en-IN")}`,
        gst_rate_half: b.gstHalf,
        cgst_amount: `₹${b.cgstAmt.toLocaleString("en-IN")}`,
        sgst_amount: `₹${b.sgstAmt.toLocaleString("en-IN")}`,
        gst_total_amount: `₹${b.totalGst.toLocaleString("en-IN")}`,
        delivery_charge: "FREE",
        total_amount: `₹${b.netAmount.toLocaleString("en-IN")}`,
        payment_method: orderObj.payment_method,
        payment_status: orderObj.payment_status,
        delivery_address: `${formatSmartInvoiceAddress(orderObj)}`,
        gps_coords: orderObj.gps_coords || "N/A",
        items_html: itemsHtml
      };
      try {
        await emailjs.send(SUPABASE_CONFIG.EMAILJS_SERVICE_ID, invoiceTemplateId, params);
        return { sent: true };
      } catch (e) {
        console.warn("Invoice mail failed:", e);
        return { sent: false, reason: e?.text || e?.message || "EmailJS error" };
      }
    }

    function sendEmailInvoiceBackground(orderObj) {
      sendEmailInvoiceToCustomer(orderObj).catch(() => {});
    }

    function handleUpiPlaceOrder(e) {
      e.preventDefault();
      if (!document.getElementById("checkout-form").reportValidity() || !cart.length) return;
      const pricing = computeCheckoutPricing();
      window.location.href = `upi://pay?pa=${encodeURIComponent(SUPABASE_CONFIG.UPI_ID || "store@upi")}&pn=${encodeURIComponent(SUPABASE_CONFIG.UPI_NAME || "eBuy.in")}&am=${pricing.totalAmount}&cu=INR`;
    }

    function clearUpiWatchers() {
      clearTimeout(upiWatchTimer);
      clearInterval(upiCountdownInterval);
      upiWatchTimer = null;
      upiCountdownInterval = null;
    }

    function openUpiConfirmModal(orderPayload) {
      pendingUpiOrder = orderPayload;
      document.getElementById("upi-confirm-order-no").textContent = orderPayload.order_number;
      document.getElementById("upi-confirm-amount").textContent = `₹${Number(orderPayload.total_amount).toLocaleString("en-IN")}`;
      document.getElementById("upi-confirm-modal").classList.remove("hidden");
      syncBodyScrollLock();

      clearUpiWatchers();
      let leftSec = 180;
      const timerEl = document.getElementById("upi-confirm-timer");
      const paint = () => {
        const m = String(Math.floor(leftSec / 60)).padStart(2, "0");
        const s = String(leftSec % 60).padStart(2, "0");
        if (timerEl) timerEl.textContent = `${m}:${s}`;
      };
      paint();
      upiCountdownInterval = setInterval(() => {
        leftSec -= 1;
        paint();
        if (leftSec <= 0) clearInterval(upiCountdownInterval);
      }, 1000);

      upiWatchTimer = setTimeout(() => {
        cancelPendingUpiOrder("UPI timeout - payment not received");
      }, 180000);
    }

    async function confirmPendingUpiOrder() {
      const orderPayload = pendingUpiOrder;
      if (!orderPayload) return;
      clearUpiWatchers();
      document.getElementById("upi-confirm-modal").classList.add("hidden");
      syncBodyScrollLock();

      if (orderPayload.coupon_code) {
        markCouponUsed(orderPayload.coupon_code, orderPayload.customer_email, orderPayload.phone);
      }
      if (orderPayload._voucherObj && orderPayload._voucherObj.amountUsed > 0) {
        await persistGiftVoucherRedemption(orderPayload.order_number, orderPayload._voucherObj);
      }
      appliedCoupon = null;
      appliedGiftVoucher = null;
      syncCouponChipsUi();
      syncGiftVoucherButton();

      const confirmed = {
        ...orderPayload,
        payment_status: "Paid",
        order_status: "Placed",
        tracking_history: [
          ...(orderPayload.tracking_history || []),
          { status: "Paid & Confirmed", location: orderPayload.current_location, gps: orderPayload.gps_coords, time: new Date().toLocaleString() }
        ]
      };

      if (db) {
        db.from("orders").update({
          payment_status: "Paid",
          order_status: "Placed",
          tracking_history: confirmed.tracking_history
        }).eq("order_number", confirmed.order_number).then(() => {}).catch(() => {});
      }

      sendEmailInvoiceBackground(confirmed);
      pendingUpiOrder = null;
      showEbuyInvoiceModal(confirmed, "");
      showSmartOrderSuccessPopup(confirmed);
    }

    async function cancelPendingUpiOrder(reason = "Payment not completed") {
      const orderPayload = pendingUpiOrder;
      if (!orderPayload) return;
      clearUpiWatchers();
      document.getElementById("upi-confirm-modal").classList.add("hidden");
      syncBodyScrollLock();

      const cancelled = {
        ...orderPayload,
        payment_status: "Cancelled",
        order_status: "Cancelled",
        current_location: `Cancelled (${reason})`
      };

      if (db) {
        db.from("orders").update({
          payment_status: "Cancelled",
          order_status: "Cancelled",
          current_location: cancelled.current_location
        }).eq("order_number", cancelled.order_number).then(() => {}).catch(() => {});
      }

      pendingUpiOrder = null;
      showEbuyToast("Payment not completed — Order Cancelled", "error", 1);
    }

    function buildOrderPayload(method, payStatus, upiRef) {
      const name = document.getElementById("cust-name").value.trim();
      const email = document.getElementById("cust-email").value.trim();
      const phone = document.getElementById("cust-phone").value.trim();
      const house = document.getElementById("cust-house")?.value.trim() || "";
      const street = document.getElementById("cust-street")?.value.trim() || "";
      const nearby = document.getElementById("cust-nearby")?.value.trim() || "";
      const baseAddress = document.getElementById("cust-address").value.trim();
      const extraParts = [
        house ? `House: ${house}` : "",
        street ? `Street: ${street}` : "",
        nearby ? `Nearby: ${nearby}` : ""
      ].filter(Boolean);
      const address = extraParts.length ? `${extraParts.join(", ")}, ${baseAddress}` : baseAddress;
      const city = document.getElementById("cust-city").value.trim();
      const pincode = document.getElementById("cust-pincode").value.trim();
      savedCustomer = { name, email, phone, house, street, nearby, address: baseAddress, city, pincode };
      localStorage.setItem("ebuy_customer_profile", JSON.stringify(savedCustomer));
      handleSessionUpdate(currentUser);
      syncAddressHeader();
      const gps = pickedLatLng ? `${pickedLatLng.lat}, ${pickedLatLng.lng}` : null;
      const exactLoc = currentExactLocation || `${address}, ${city} - ${pincode}`;
      const expectedDeliveryIso = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString();
      const pricing = computeCheckoutPricing();
      const voucherSnapshot = appliedGiftVoucher && pricing.voucherDiscount > 0
        ? { ...appliedGiftVoucher, amountUsed: pricing.voucherDiscount }
        : null;
      return {
        order_number: generateRandomOrderNumber(),
        customer_email: email,
        customer_name: name,
        phone,
        address,
        city,
        pincode,
        items: cart,
        total_amount: pricing.totalAmount,
        coupon_code: appliedCoupon && pricing.couponDiscount > 0 ? appliedCoupon.code : null,
        coupon_discount: pricing.couponDiscount,
        gift_voucher_code: voucherSnapshot ? voucherSnapshot.code : null,
        gift_voucher_discount: voucherSnapshot ? voucherSnapshot.amountUsed : 0,
        _voucherObj: voucherSnapshot,
        payment_method: method,
        upi_ref: upiRef || null,
        payment_status: payStatus,
        order_status: "Placed",
        expected_delivery_at: expectedDeliveryIso,
        current_location: exactLoc,
        gps_coords: gps,
        tracking_history: [{ status: "Placed", location: exactLoc, gps, time: new Date().toLocaleString() }]
      };
    }

    async function placeOrder(e) {
      e.preventDefault();
      if (!cart.length) return;

      const nameEl = document.getElementById("cust-name");
      const emailEl = document.getElementById("cust-email");
      const phoneEl = document.getElementById("cust-phone");
      const houseEl = document.getElementById("cust-house");
      const streetEl = document.getElementById("cust-street");
      const nearbyEl = document.getElementById("cust-nearby");
      const addressEl = document.getElementById("cust-address");
      const cityEl = document.getElementById("cust-city");
      const pincodeEl = document.getElementById("cust-pincode");

      const name = (nameEl?.value || "").trim();
      const email = (emailEl?.value || "").trim();
      const phone = (phoneEl?.value || "").replace(/\D/g, "");
      const house = (houseEl?.value || "").trim();
      const street = (streetEl?.value || "").trim();
      const nearby = (nearbyEl?.value || "").trim();
      const address = (addressEl?.value || "").trim();
      const city = (cityEl?.value || "").trim();
      const pincode = (pincodeEl?.value || "").replace(/\D/g, "");

      if (!name) return focusMissingCheckoutField(nameEl);
      if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return focusMissingCheckoutField(emailEl);
      if (phone.length !== 10) return focusMissingCheckoutField(phoneEl);
      if (!house) return focusMissingCheckoutField(houseEl);
      if (!street) return focusMissingCheckoutField(streetEl);
      if (!nearby) return focusMissingCheckoutField(nearbyEl);
      if (!address) return focusMissingCheckoutField(addressEl);
      if (!city) return focusMissingCheckoutField(cityEl);
      if (pincode.length !== 6) return focusMissingCheckoutField(pincodeEl);

      const paymentSelect = document.getElementById("cust-payment");
      const paymentHint = document.getElementById("payment-mode-hint");
      if (!validatePaymentModeSmart(paymentSelect, paymentHint)) {
        return;
      }
      const method = paymentSelect.value;

      const submitBtn = document.getElementById("place-order-btn");
      if (submitBtn) { submitBtn.disabled = true; submitBtn.textContent = "Placing Order..."; }

      try {
        if (method === "UPI") {
          const payload = buildOrderPayload("UPI", "Pending Payment", null);
          payload.order_status = "Pending Payment";
          const dbPayload = { ...payload };
          delete dbPayload.coupon_code;
          delete dbPayload.coupon_discount;
          delete dbPayload.gift_voucher_code;
          delete dbPayload.gift_voucher_discount;
          delete dbPayload._voucherObj;
          const { error } = await db.from("orders").insert([dbPayload]);
          if (error) return showEbuyToast(error.message, "error");

          cart = [];
          saveCart();
          closeCheckout();

          const upiId = SUPABASE_CONFIG?.UPI_ID || "8882489089-2@axl";
          const upiName = SUPABASE_CONFIG?.UPI_NAME || "eBuy.in";
          openUpiConfirmModal(payload);
          window.location.href = `upi://pay?pa=${encodeURIComponent(upiId)}&pn=${encodeURIComponent(upiName)}&am=${payload.total_amount}&cu=INR&tn=${encodeURIComponent(payload.order_number)}`;
          return;
        }

        const payload = buildOrderPayload("COD", "COD Pending", null);
        const dbPayload = { ...payload };
        delete dbPayload.coupon_code;
        delete dbPayload.coupon_discount;
        delete dbPayload.gift_voucher_code;
        delete dbPayload.gift_voucher_discount;
        delete dbPayload._voucherObj;
        const { error } = await db.from("orders").insert([dbPayload]);
        if (error) return showEbuyToast(error.message, "error");

        if (payload.coupon_code) {
          markCouponUsed(payload.coupon_code, payload.customer_email, payload.phone);
        }
        if (payload._voucherObj && payload._voucherObj.amountUsed > 0) {
          await persistGiftVoucherRedemption(payload.order_number, payload._voucherObj);
        }
        appliedCoupon = null;
        appliedGiftVoucher = null;
        syncCouponChipsUi();
        syncGiftVoucherButton();
        cart = [];
        saveCart();
        closeCheckout();
        sendEmailInvoiceBackground(payload);
        showEbuyInvoiceModal(payload, "");
        showSmartOrderSuccessPopup(payload);
      } finally {
        syncCheckoutSubmitGate();
      }
    }

    function copyInvoiceAddressText(text) {
      navigator.clipboard?.writeText(text || "").catch(() => {});
      showEbuyToast("Address copied!");
    }

    function copyInvoiceOrderNo(orderNo) {
      navigator.clipboard?.writeText(orderNo || "").catch(() => {});
      showEbuyToast("Order ID copied!");
    }

    function openOrderInTracker() {
      const orderNo = activeInvoiceOrder?.order_number || "";
      document.getElementById("invoice-modal")?.classList.add("hidden");
      syncBodyScrollLock();
      openMyOrders().then(() => {
        const inp = document.getElementById("modal-track-input");
        if (inp && orderNo) {
          inp.value = orderNo;
          trackOrderFromModal();
        }
      });
    }

    function printInvoiceModal() {
      const area = document.getElementById("invoice-printable-area");
      if (!area) return;
      const win = window.open("", "_blank", "width=480,height=720");
      if (!win) return;
      win.document.write(`<!DOCTYPE html><html><head><title>eBuy.in Invoice</title><style>body{font-family:Inter,Arial,sans-serif;margin:12px;background:#fff;color:#0f172a;}@media print{body{margin:0;}}</style></head><body>${area.innerHTML}</body></html>`);
      win.document.close();
      win.focus();
      setTimeout(() => { win.print(); win.close(); }, 250);
    }

    function shareInvoiceSummary() {
      const o = activeInvoiceOrder;
      if (!o) return;
      const text = `eBuy.in GST Invoice ${o.order_number} | Total: ₹${Number(o.total_amount || 0).toLocaleString("en-IN")} | Status: ${o.order_status} (${o.payment_method})`;
      if (navigator.share) {
        navigator.share({ title: `eBuy.in Invoice ${o.order_number}`, text }).catch(() => {});
      } else {
        navigator.clipboard?.writeText(text).catch(() => {});
      }
    }

    function getInvoiceSmartGuidance(o, displayPayStatus, netAmount) {
      const method = String(o.payment_method || "").toUpperCase();
      const orderStatus = String(o.order_status || "");
      const isCancelled = /cancel/i.test(orderStatus) || /cancel/i.test(displayPayStatus);
      const isRefundPending = /refund/i.test(displayPayStatus);
      const isPaid = /paid|verified/i.test(displayPayStatus);

      if (isCancelled) {
        return {
          docLabel: "CANCELLED INVOICE",
          headline: "Order Cancelled — No payment due",
          detail: isRefundPending
            ? "Refund is queued back to your original payment source."
            : "Kept for billing record only.",
          bannerBg: "#fef2f2",
          bannerBorder: "#fecaca",
          bannerFg: "#991b1b",
          totalLabel: "Cancelled Total",
          stepIndex: -1
        };
      }
      if (isPaid) {
        return {
          docLabel: "PAID GST INVOICE",
          headline: "Payment verified — Order confirmed",
          detail: "Original tax invoice ready for billing & warranty.",
          bannerBg: "#f0fdf4",
          bannerBorder: "#bbf7d0",
          bannerFg: "#166534",
          totalLabel: `Grand Total (Paid via ${method || "UPI"})`,
          stepIndex: /deliver/i.test(orderStatus) ? 3 : /out|ship/i.test(orderStatus) ? 2 : 1
        };
      }
      if (method === "COD") {
        return {
          docLabel: "COD TAX INVOICE",
          headline: `Pay ₹${Number(netAmount || 0).toLocaleString("en-IN")} at doorstep`,
          detail: "Order confirmed; cash or UPI accepted on delivery.",
          bannerBg: "#fffbeb",
          bannerBorder: "#fde68a",
          bannerFg: "#92400e",
          totalLabel: "Payable on Delivery (COD)",
          stepIndex: /deliver/i.test(orderStatus) ? 3 : /out|ship/i.test(orderStatus) ? 2 : 1
        };
      }
      return {
        docLabel: "PROVISIONAL INVOICE",
        headline: "Awaiting UPI payment confirmation",
        detail: "Complete UPI payment to lock order confirmation.",
        bannerBg: "#eff6ff",
        bannerBorder: "#bfdbfe",
        bannerFg: "#1e40af",
        totalLabel: "Amount Due (UPI)",
        stepIndex: 0
      };
    }

    function renderFulfillmentStepper(_stepIndex) {
      return "";
    }

    function showEbuyInvoiceModal(o, _mailText) {
      activeInvoiceOrder = o;
      const displayPayStatus = getDisplayPaymentStatus(o);
      const isPaid = /paid|verified/i.test(displayPayStatus);
      const isRefundOrCancel = /cancel|refund/i.test(displayPayStatus) || /cancel/i.test(o.order_status || "");
      const statusBg = isRefundOrCancel ? "#fee2e2" : isPaid ? "#dcfce7" : "#fef3c7";
      const statusFg = isRefundOrCancel ? "#b91c1c" : isPaid ? "#15803d" : "#b45309";
      const b = computeInvoiceBreakdown(o);
      const smart = getInvoiceSmartGuidance(o, displayPayStatus, b.netAmount);
      const badgeEl = document.getElementById("invoice-doc-badge");
      if (badgeEl) badgeEl.textContent = smart.docLabel;

      const expectedDeliveryLabel = formatExpectedDeliveryLabel(o);
      const fullAddr = formatSmartInvoiceAddress(o);
      const escapedOrderNo = String(o.order_number || "").replace(/\\/g, "\\\\").replace(/'/g, "\\'");
      const issuedDate = o.created_at
        ? new Date(o.created_at).toLocaleDateString("en-IN", { day: "2-digit", month: "short", year: "numeric" })
        : new Date().toLocaleDateString("en-IN", { day: "2-digit", month: "short", year: "numeric" });
      const mailHtml = "";
      const riderLine = o.rider_name
        ? `<div style="font-size:10px;color:#334155;font-weight:700;">Rider: ${o.rider_name}${o.rider_phone ? ` (${o.rider_phone})` : ""}</div>`
        : "";
      const payNoteLine = String(o.payment_method || "").toUpperCase() === "COD" && !isRefundOrCancel && !isPaid
        ? `<div style="font-size:9.5px;color:#92400e;font-weight:700;">Payable on Delivery: &#8377;${b.netAmount.toLocaleString("en-IN")}</div>`
        : "";

      document.getElementById("invoice-printable-area").innerHTML = `
        <div style="background:linear-gradient(90deg,#2874f0 0%,#3b82f6 65%,#1e40af 100%);color:#fff;padding:12px 14px;display:flex;justify-content:space-between;align-items:flex-start;gap:10px;">
          <div style="min-width:0;">
            <div style="font-size:20px;font-weight:800;letter-spacing:-0.02em;line-height:1.05;">eBuy.in</div>
            <div style="font-size:10.5px;color:#dbeafe;margin-top:3px;word-break:break-all;">${ADMIN_INVOICE_EMAIL}</div>
            <div style="font-size:10px;color:#fde047;margin-top:2px;font-weight:700;">GSTIN: ${b.gstin} &bull; Issued ${issuedDate}</div>
          </div>
          <div style="text-align:right;flex-shrink:0;">
            <button type="button" onclick="copyInvoiceOrderNo('${escapedOrderNo}')" title="Copy Order ID" style="display:inline-block;background:#ffe500;color:#0f172a;font-weight:800;font-size:10px;padding:3px 9px;border-radius:999px;border:none;cursor:pointer;">${o.order_number}</button>
            <div style="font-size:11px;color:#eff6ff;margin-top:5px;font-weight:800;">${o.payment_method}</div>
          </div>
        </div>

        <div style="padding:8px 14px;background:${smart.bannerBg};border-bottom:1px solid ${smart.bannerBorder};display:flex;justify-content:space-between;align-items:center;gap:8px;">
          <div style="min-width:0;">
            <div style="font-size:11px;font-weight:800;color:${smart.bannerFg};line-height:1.25;">${smart.headline}</div>
            <div style="font-size:9.8px;color:#475569;margin-top:1px;">${smart.detail}</div>
          </div>
          <span style="font-size:9.5px;font-weight:800;color:${smart.bannerFg};white-space:nowrap;background:#fff;padding:2px 7px;border-radius:999px;border:1px solid ${smart.bannerBorder};">${smart.docLabel}</span>
        </div>

        <div style="padding:10px 14px;background:#eff6ff;border-bottom:1px solid #dbeafe;display:flex;justify-content:space-between;gap:10px;align-items:flex-start;">
          <div style="min-width:0;flex:1;">
            <div style="font-size:9.5px;font-weight:800;text-transform:uppercase;color:#2874f0;letter-spacing:0.04em;">Billed &amp; Shipped To</div>
            <div style="font-weight:800;color:#0f172a;margin-top:2px;font-size:12px;">${o.customer_name} &bull; ${o.phone || "N/A"}</div>
            <div style="color:#334155;font-size:10.5px;margin-top:1px;word-break:break-all;">${o.customer_email}</div>
            <div style="color:#475569;font-size:10.5px;line-height:1.4;margin-top:3px;word-break:break-word;">${fullAddr}</div>
            ${mailHtml}
          </div>
          <div style="text-align:right;flex-shrink:0;display:flex;flex-direction:column;align-items:flex-end;gap:4px;">
            <span style="display:inline-block;background:${statusBg};color:${statusFg};font-weight:800;font-size:10px;padding:3px 9px;border-radius:999px;">${displayPayStatus}</span>
            ${payNoteLine}
            <div style="font-size:10.5px;color:#0f172a;font-weight:700;">Order: ${o.order_status}</div>
            ${riderLine}
          </div>
        </div>

        <div style="padding:7px 14px;background:#fefce8;border-bottom:1px solid #fef08a;display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:10.5px;font-weight:800;">
          <span style="color:#854d0e;">Offer Applied: ${b.offerName}</span>
          <span style="color:#15803d;white-space:nowrap;">${b.savedLabel}</span>
        </div>

        <div style="padding:4px 14px;background:#fff;">
          ${(o.items || []).map((i, idx) => {
            const imgSrc = resolveInvoiceItemImage(i);
            const sizeLabel = getItemSize(i, idx);
            const articleCode = getItemArticleCode(i, idx);
            const uanCode = getItemUanCode(i, idx);
            const monogram = getItemMonogram(i);
            const hasRealImg = imgSrc && imgSrc !== FALLBACK_IMG;
            return `
            <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:10px;border-bottom:1px dashed #e2e8f0;padding:9px 0;">
              <div style="display:flex;align-items:flex-start;gap:10px;min-width:0;flex:1;">
                ${hasRealImg
                  ? `<img src="${imgSrc}" alt="${i.name || "Product"}" onerror="this.style.display='none';this.nextElementSibling.style.display='flex';" style="width:52px;height:52px;border-radius:9px;object-fit:cover;border:1px solid #e2e8f0;background:#f8fafc;flex-shrink:0;" /><div style="display:none;width:52px;height:52px;border-radius:9px;border:1px solid #bfdbfe;background:#eff6ff;color:#1d4ed8;font-weight:800;font-size:13px;align-items:center;justify-content:center;flex-shrink:0;">${monogram}</div>`
                  : `<div style="display:flex;width:52px;height:52px;border-radius:9px;border:1px solid #bfdbfe;background:#eff6ff;color:#1d4ed8;font-weight:800;font-size:13px;align-items:center;justify-content:center;flex-shrink:0;">${monogram}</div>`
                }
                <div style="min-width:0;flex:1;">
                  <div style="font-weight:800;color:#0f172a;font-size:12px;line-height:1.3;word-break:break-word;">${i.name}</div>
                  <div style="font-size:10px;color:#64748b;line-height:1.45;margin-top:2px;word-break:break-word;">
                    Article: ${articleCode}<br/>
                    UAN: ${uanCode} &bull; Size: ${sizeLabel} &bull; Qty: <span style="color:#2874f0;font-weight:800;">${i.qty}</span>
                  </div>
                </div>
              </div>
              <b style="color:#0f172a;white-space:nowrap;font-size:12.5px;padding-top:1px;">&#8377;${Number(i.price * i.qty).toLocaleString("en-IN")}</b>
            </div>
          `;
          }).join("")}

          <div style="padding:8px 0 6px;display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:8px;font-size:10px;color:#475569;">
            <div style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;padding:6px 8px;min-width:0;overflow:hidden;">
              <div style="font-weight:800;color:#0f172a;font-size:9.5px;text-transform:uppercase;">HSN / Tax Info</div>
              <div style="margin-top:2px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">SAC/HSN: 9997 &bull; GST: ${b.gstRate}%</div>
            </div>
            <div style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;padding:6px 8px;min-width:0;overflow:hidden;">
              <div style="font-weight:800;color:#0f172a;font-size:9.5px;text-transform:uppercase;">Expected Delivery</div>
              <div style="margin-top:2px;font-weight:800;color:#0f172a;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">${expectedDeliveryLabel}</div>
            </div>
          </div>
        </div>

        <div style="padding:9px 14px;background:#f8fafc;border-top:1px dashed #cbd5e1;font-size:11px;line-height:1.65;">
          <div style="display:flex;justify-content:space-between;"><span>Subtotal (MRP)</span><b>&#8377;${b.mrpSubtotal.toLocaleString("en-IN")}</b></div>
          <div style="display:flex;justify-content:space-between;color:#15803d;"><span>Offer Discount</span><b>- &#8377;${b.discountAmt.toLocaleString("en-IN")}</b></div>
          ${o.coupon_code ? `<div style="display:flex;justify-content:space-between;color:#15803d;"><span>Coupon (${o.coupon_code})</span><b>- &#8377;${Number(o.coupon_discount || 0).toLocaleString("en-IN")}</b></div>` : ""}
          ${o.gift_voucher_code ? `<div style="display:flex;justify-content:space-between;color:#1d4ed8;"><span>Gift Voucher (${o.gift_voucher_code})</span><b>- &#8377;${Number(o.gift_voucher_discount || 0).toLocaleString("en-IN")}</b></div>` : ""}
          <div style="display:flex;justify-content:space-between;"><span>Platform Fee</span><b>${b.platformFee > 0 ? `&#8377;${b.platformFee.toLocaleString("en-IN")}` : "FREE"}</b></div>
          <div style="display:flex;justify-content:space-between;"><span>Taxable Value</span><b>&#8377;${b.taxableAmt.toLocaleString("en-IN")}</b></div>
          <div style="display:flex;justify-content:space-between;"><span>CGST (${b.gstHalf}%) + SGST (${b.gstHalf}%)</span><b style="color:#2874f0;">&#8377;${b.totalGst.toLocaleString("en-IN")}</b></div>
          <div style="display:flex;justify-content:space-between;"><span>Shipment Charge</span><b style="color:#15803d;">FREE</b></div>
        </div>

        <div style="background:#eff6ff;border-top:2px solid #2874f0;padding:11px 14px;display:flex;justify-content:space-between;align-items:center;gap:8px;">
          <span style="font-weight:800;color:#1e3a8a;font-size:12px;">${smart.totalLabel}</span>
          <span style="font-weight:800;color:#2874f0;font-size:16px;white-space:nowrap;">&#8377;${b.netAmount.toLocaleString("en-IN")}</span>
        </div>
      `;
      document.getElementById("invoice-modal").classList.remove("hidden");
      resetModalScroll("invoice-modal");
      syncBodyScrollLock();
    }

    function continueToShopping() {
      document.getElementById("invoice-modal").classList.add("hidden");
      closeOrdersModal();
      syncBodyScrollLock();
    }

    function getOrderCancelReason(o) {
      if (!o) return "";
      const meta = parseOrderMetadata(o.metadata);
      if (o.cancel_reason && String(o.cancel_reason).trim()) return String(o.cancel_reason).trim();
      if (meta?.cancel_reason && String(meta.cancel_reason).trim()) return String(meta.cancel_reason).trim();
      if (meta?.customer_cancel_reason && String(meta.customer_cancel_reason).trim()) return String(meta.customer_cancel_reason).trim();
      if (Array.isArray(o.tracking_history)) {
        const lastWithReason = [...o.tracking_history].reverse().find(h => h && h.reason && String(h.reason).trim());
        if (lastWithReason) return String(lastWithReason.reason).trim();
      }
      if (typeof o.current_location === "string") {
        const match = o.current_location.match(/^Cancelled\s*\((.+)\)$/i);
        if (match && match[1]) return match[1].trim();
      }
      return "";
    }

    function getOrderTrackingStageIndex(o) {
      const status = String(o?.order_status || "").toLowerCase();
      if (/cancel/.test(status)) return -1;
      if (/deliver/.test(status)) return 3;
      if (/out|ship|rider|transit|dispatch/.test(status)) return 2;
      if (/pack|confirm|process|prepar/.test(status)) return 1;
      return 0;
    }

    function renderOrderTrackerBar(o) {
      const stageIdx = getOrderTrackingStageIndex(o);
      if (stageIdx < 0) {
        return `
          <div class="px-3 py-2 rounded-xl bg-red-50 border border-red-200 text-[11px] font-bold text-red-700 flex items-center justify-between gap-2">
            <span>Tracking Stopped &bull; Order Cancelled</span>
            <span class="text-[10px] font-extrabold uppercase">Closed</span>
          </div>
        `;
      }
      const stages = [
        { key: "Placed", note: "Order received" },
        { key: "Packing", note: "Quality check & pack" },
        { key: "Rider", note: "Out for delivery" },
        { key: "Delivered", note: "Completed" }
      ];
      const pct = Math.round(((stageIdx + 1) / stages.length) * 100);
      const latestLoc = o?.current_location && !/^cancelled/i.test(String(o.current_location))
        ? String(o.current_location)
        : stages[stageIdx].note;

      return `
        <div class="bg-white border border-slate-200 rounded-xl p-2.5 space-y-2">
          <div class="flex items-center justify-between gap-2 text-[11px]">
            <span class="font-extrabold text-slate-900">Live Tracking &bull; <span class="text-[#2874f0]">${stages[stageIdx].key}</span></span>
            <span class="text-[10px] font-bold text-slate-500 truncate max-w-[55%]">${latestLoc}</span>
          </div>
          <div class="w-full h-1.5 rounded-full bg-slate-200 overflow-hidden">
            <div class="h-full rounded-full bg-[#2874f0] transition-all" style="width:${pct}%"></div>
          </div>
          <div class="grid grid-cols-4 gap-1 text-[10px]">
            ${stages.map((st, i) => {
              const done = i <= stageIdx;
              const active = i === stageIdx;
              return `
                <div class="text-center ${active ? "text-[#1d4ed8] font-extrabold" : done ? "text-slate-800 font-bold" : "text-slate-400 font-medium"}">
                  <span class="inline-block w-1.5 h-1.5 rounded-full mr-0.5 align-middle ${done ? "bg-[#2874f0]" : "bg-slate-300"}"></span>${st.key}
                </div>
              `;
            }).join("")}
          </div>
        </div>
      `;
    }

    function renderOrderCards(orders) {
      cachedOrdersList = orders || [];
      const body = document.getElementById("orders-modal-body");
      if (!cachedOrdersList.length) {
        body.innerHTML = `<p class="text-sm text-slate-500">No orders found.</p>`;
        return;
      }
      body.innerHTML = cachedOrdersList.map((o, idx) => {
        const canCancel = o.order_status !== "Cancelled" && o.order_status !== "Delivered";
        const isDelivered = o.order_status === "Delivered";
        const cancelReason = o.order_status === "Cancelled" ? getOrderCancelReason(o) : "";
        const review = getOrderReview(o);
        const starsHtml = [1, 2, 3, 4, 5].map(n => `
          <button type="button" onclick="setOrderRatingDraft('${o.order_number}', ${n})"
            class="text-lg leading-none ${n <= review.rating ? "text-amber-400" : "text-slate-300"} hover:text-amber-400">&#9733;</button>
        `).join("");

        return `
          <div class="border rounded-2xl p-4 bg-slate-50 space-y-2.5 text-xs">
            <div class="flex justify-between items-center flex-wrap gap-1">
              <b class="text-sm text-[#2874f0]">${o.order_number}</b>
              <span class="px-2 py-0.5 rounded-full font-bold ${o.order_status === "Cancelled" ? "bg-red-100 text-red-700" : "bg-blue-100 text-blue-700"}">${o.order_status}</span>
            </div>
            ${renderOrderTrackerBar(o)}
            <div>Payment: <b>${o.payment_status}</b> (${o.payment_method}) &bull; Total: <b>&#8377;${o.total_amount}</b></div>
            <div>Expected Delivery Date: <b>${formatExpectedDeliveryLabel(o)}</b></div>
            ${o.rider_name ? `<div>Rider: <b>${o.rider_name}</b> (${o.rider_phone || "N/A"})${o.rider_vehicle ? ` &bull; ${o.rider_vehicle}` : ""}</div>` : ""}
            ${o.order_status === "Cancelled" ? `
              <div class="px-3 py-2 rounded-xl bg-red-50 border border-red-200 text-red-800 text-[11px] font-semibold">
                Cancel Reason: <span class="font-bold">${cancelReason || "Not provided"}</span>
              </div>
            ` : ""}
            <div class="flex gap-2 pt-1">
              <button onclick="showEbuyInvoiceModal(cachedOrdersList[${idx}],'')" class="flex-1 bg-[#2874f0] text-white font-bold py-2 rounded-xl">Invoice</button>
              ${canCancel ? `<button onclick="cancelOrderByCustomer('${o.order_number}')" class="px-4 bg-red-600 text-white font-bold py-2 rounded-xl">Cancel Order</button>` : ""}
            </div>
            ${isDelivered && !review.submitted ? `
              <div id="review-box-${o.order_number}" class="mt-2 pt-2.5 border-t border-slate-200 space-y-2 bg-white rounded-xl p-3">
                <div class="flex items-center justify-between gap-2">
                  <span class="text-[11px] font-extrabold text-slate-800">Rating &amp; Comment</span>
                  <div class="flex items-center gap-0.5">${starsHtml}</div>
                </div>
                <textarea id="review-comment-${o.order_number}" rows="2" placeholder="Write your comment (optional)..."
                  class="w-full px-3 py-2 border border-slate-300 rounded-xl text-xs outline-none focus:border-[#2874f0]">${review.comment.replace(/</g, "&lt;")}</textarea>
                <div class="flex justify-end">
                  <button type="button" onclick="saveOrderReview('${o.order_number}')"
                    class="px-3.5 py-1.5 rounded-lg bg-slate-900 hover:bg-slate-800 text-white text-[11px] font-bold">
                    Submit
                  </button>
                </div>
              </div>
            ` : ""}
          </div>
        `;
      }).join("");
    }

    function cancelOrderByCustomer(orderNumber) {
      const o = cachedOrdersList.find(x => x.order_number === orderNumber);
      if (!o) return;
      pendingCancelOrderNumber = orderNumber;
      document.getElementById("cancel-order-number-label").textContent = orderNumber;
      const input = document.getElementById("cancel-reason-input");
      input.value = "";
      syncCancelReasonState();
      document.getElementById("cancel-reason-modal").classList.remove("hidden");
      syncBodyScrollLock();
      setTimeout(() => input.focus(), 50);
    }

    function closeCancelReasonModal() {
      pendingCancelOrderNumber = "";
      document.getElementById("cancel-reason-modal").classList.add("hidden");
      syncBodyScrollLock();
    }

    function syncCancelReasonState() {
      const val = (document.getElementById("cancel-reason-input")?.value || "").trim();
      const btn = document.getElementById("confirm-cancel-order-btn");
      const err = document.getElementById("cancel-reason-error");
      const valid = val.length >= 3;
      if (btn) btn.disabled = !valid;
      if (err) {
        err.textContent = valid ? "" : "An order cannot be cancelled without a reason (min 3 characters).";
        err.classList.toggle("hidden", valid);
      }
    }

    function parseOrderMetadata(meta) {
      if (!meta) return {};
      if (typeof meta === "object") return meta;
      if (typeof meta === "string") {
        try { return JSON.parse(meta); } catch (_e) { return {}; }
      }
      return {};
    }

    async function submitOrderCancellation() {
      const orderNumber = pendingCancelOrderNumber;
      const o = cachedOrdersList.find(x => x.order_number === orderNumber);
      const reason = (document.getElementById("cancel-reason-input")?.value || "").trim();
      if (!o || reason.length < 3) {
        syncCancelReasonState();
        return;
      }

      const btn = document.getElementById("confirm-cancel-order-btn");
      if (btn) { btn.disabled = true; btn.textContent = "Cancelling..."; }

      try {
        const nextPayStatus = o.payment_status === "Paid" ? "Refund Pending" : "Cancelled";
        const nextMeta = {
          ...parseOrderMetadata(o.metadata),
          cancel_reason: reason,
          customer_cancel_reason: reason,
          cancelled_by: "customer",
          cancelled_at: new Date().toISOString()
        };
        const nextHistory = [
          ...(Array.isArray(o.tracking_history) ? o.tracking_history : []),
          { status: "Cancelled", reason, location: `Cancelled (${reason})`, time: new Date().toLocaleString() }
        ];

        const baseFilterCol = o.id ? "id" : "order_number";
        const baseFilterVal = o.id ? o.id : orderNumber;

        let { data: updatedRows, error } = await db.from("orders")
          .update({
            order_status: "Cancelled",
            payment_status: nextPayStatus,
            cancel_reason: reason,
            current_location: `Cancelled (${reason})`,
            metadata: nextMeta,
            tracking_history: nextHistory
          })
          .eq(baseFilterCol, baseFilterVal)
          .select("id, order_number, order_status");

        if (error && /cancel_reason|metadata|column/i.test(error.message || "")) {
          const retry1 = await db.from("orders")
            .update({
              order_status: "Cancelled",
              payment_status: nextPayStatus,
              current_location: `Cancelled (${reason})`,
              tracking_history: nextHistory
            })
            .eq(baseFilterCol, baseFilterVal)
            .select("id, order_number, order_status");
          error = retry1.error;
          updatedRows = retry1.data;
        }

        if (error) {
          const retry2 = await db.from("orders")
            .update({
              order_status: "Cancelled",
              payment_status: nextPayStatus,
              current_location: `Cancelled (${reason})`
            })
            .eq(baseFilterCol, baseFilterVal)
            .select("id, order_number, order_status");
          error = retry2.error;
          updatedRows = retry2.data;
        }

        if (error) return showEbuyToast(error.message, "error");
        if (!updatedRows || !updatedRows.length) {
          return showEbuyToast("Update blocked (check Supabase RLS policy on orders).", "error");
        }

        sendEmailInvoiceBackground({
          ...o,
          order_status: "Cancelled",
          payment_status: nextPayStatus
        });
        closeCancelReasonModal();
        showEbuyToast("Order Cancelled");
        openMyOrders();
      } finally {
        if (btn) { btn.textContent = "Confirm Cancel"; }
        syncCancelReasonState();
      }
    }

    async function trackOrderFromModal() {
      const num = document.getElementById("modal-track-input").value.trim().toUpperCase();
      if (!num) return openMyOrders();
      const seq = ++ordersRequestSeq;
      const body = document.getElementById("orders-modal-body");
      body.innerHTML = `<p class="text-xs font-semibold text-slate-500 py-6 text-center">Searching order ${num}...</p>`;
      const { data, error } = await db
        .from("orders")
        .select("*")
        .eq("order_number", num)
        .limit(5);
      if (seq !== ordersRequestSeq) return;
      if (error) {
        body.innerHTML = `<p class="text-xs text-red-600 py-4 text-center">${error.message}</p>`;
        return;
      }
      renderOrderCards(data);
    }

    async function openMyOrders() {
      const seq = ++ordersRequestSeq;
      const body = document.getElementById("orders-modal-body");
      if (cachedOrdersList.length) {
        renderOrderCards(cachedOrdersList);
      } else {
        body.innerHTML = `<p class="text-xs font-semibold text-slate-500 py-8 text-center">Loading orders...</p>`;
      }
      document.getElementById("orders-modal").classList.remove("hidden");
      resetModalScroll("orders-modal");
      syncBodyScrollLock();

      if (!db) {
        body.innerHTML = `<p class="text-xs text-red-600 py-4 text-center">Supabase is not initialized.</p>`;
        return;
      }

      const email = currentUser?.email || savedCustomer?.email;
      const q = email
        ? db.from("orders").select("*").eq("customer_email", email).order("created_at", { ascending: false }).limit(25)
        : db.from("orders").select("*").order("created_at", { ascending: false }).limit(20);

      const { data, error } = await q;
      if (seq !== ordersRequestSeq) return;
      if (error) {
        body.innerHTML = `<p class="text-xs text-red-600 py-4 text-center">${error.message}</p>`;
        return;
      }
      renderOrderCards(data);
      if (currentUser?.email && !savedCustomer?.name && data?.[0]?.customer_name) {
        savedCustomer = { ...(savedCustomer || {}), name: data[0].customer_name };
        localStorage.setItem("ebuy_customer_profile", JSON.stringify(savedCustomer));
        handleSessionUpdate(currentUser);
      }
    }

    function closeOrdersModal() {
      ordersRequestSeq += 1;
      document.getElementById("orders-modal").classList.add("hidden");
      syncBodyScrollLock();
    }

    async function triggerSampleOfferNotification() {
      showHeavyDiscountStack(5000);
      if (!("Notification" in window)) return;
      if (Notification.permission !== "granted" && (await Notification.requestPermission()) !== "granted") return;
      const topCard = buildHeavyDiscountDigestCards()[0];
      showOfferPush(`${topCard.headline} • Shop Now`, topCard.subline);
    }

    initStore();

    const HEAVY_DEAL_INTERVAL_MS = 10 * 60 * 1000;
    setInterval(() => {
      if (document.visibilityState === "visible" && db) {
        loadProducts(false);
        loadSyncedStoreCouponsAndFees(db).then(() => {
          syncCouponChipsUi();
          refreshCheckoutPriceSummary();
        });
      }
    }, HEAVY_DEAL_INTERVAL_MS);
  </script>
</body>
</html>
