import type { NextConfig } from "next";

// Menu public d'Asime : pages refaites au plus toutes les minutes (voir lib/menu.ts),
// pas de cache de composants (inutile pour une page aussi simple).
const nextConfig: NextConfig = {
  poweredByHeader: false,
};

export default nextConfig;
