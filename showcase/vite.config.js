import { defineConfig } from "vite";

export default defineConfig({
  base: "/demo/",
  build: {
    outDir: "../www/demo",
    emptyOutDir: true,
    rollupOptions: {
      input: "demo/index.tsx",
      output: { entryFileNames: "cobview.js", assetFileNames: asset => asset.names[0]?.endsWith(".css") ? "kit/cobview.css" : "assets/[name]-[hash][extname]" },
    },
  },
});
