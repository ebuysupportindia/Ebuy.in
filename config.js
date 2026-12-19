(() => {
  const SUPABASE_CONFIG = {
    URL: "https://hedhbrgajkbdbqwazzuc.supabase.co",
    ANON_KEY: "sb_publishable_16anTkJH__E7qoSqbBlCAQ_t_Jcm1C_",
    STORE_NAME: "eBuy.in",
    STORE_EMAIL: "ebuysupportindia@gmail.com",
    ADMIN_EMAIL: "ebuysupportindia@gmail.com",
    STORE_ADDRESS: "eBuy.in Fulfillment Center, Delhi, India",
    GSTIN: "07AABCE1234F1Z5",
    GST_RATE: 18,
    UPI_ID: "8882489089-2@axl",
    UPI_NAME: "eBuy.in",
    EMAILJS_PUBLIC_KEY: "yPZ6yDTR6gr7vwkMz",
    EMAILJS_SERVICE_ID: "service_0dj7orj",
    EMAILJS_TEMPLATE_ID: "template_1zjlrpo",
    EMAILJS_OTP_TEMPLATE_ID: "template_y8s0n3t"
  };

  window.SUPABASE_CONFIG = SUPABASE_CONFIG;
  window.EBUY_CONFIG = {
    ...SUPABASE_CONFIG,
    SUPABASE_URL: SUPABASE_CONFIG.URL,
    SUPABASE_ANON_KEY: SUPABASE_CONFIG.ANON_KEY
  };
  window.SUPABASE_URL = SUPABASE_CONFIG.URL;
  window.SUPABASE_ANON_KEY = SUPABASE_CONFIG.ANON_KEY;
  window.SUPABASE_KEY = SUPABASE_CONFIG.ANON_KEY;
})();
