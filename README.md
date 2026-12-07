# B2B Executive Interview Series — Single-Page Campaign Hub

Enterprise-grade B2B single-page microsite built with **Astro + Tailwind CSS**, designed for deployment on **Cloudflare Pages** (zero-database static architecture).

## Key Features
- **Bloomberg / Enterprise B2B SaaS Visual System**: High-contrast editorial layout, responsive across desktop and mobile.
- **Data-Driven Episodes (`src/data/episodes.json`)**: Easily swap YouTube IDs, executive speaker profiles, key takeaways, and whitepaper form IDs without touching UI code.
- **Official YouTube Embeds**: Privacy-enhanced (`youtube-nocookie.com`) lazy-loaded iframe player ensuring views count toward the client's official channel.
- **Marketo (`MktoForms2`) Ready Gated Modal**: Includes custom CSS overrides (`src/styles/marketo-override.css`) matching exact Marketo DOM classes (`.mktoForm`, `.mktoField`, `.mktoButton`) and a realistic interactive fallback simulator for live demos.
- **MarTech & Ad Tracking Ready**: Pre-wired Google Tag Manager (GTM), LinkedIn Insight Tag (`lintrk`), and Google Ads Conversion Event hooks.
- **SEO & Corporate Firewall Ready**: Full Open Graph (`og:*`), Twitter Card tags, and standard HTTPS port 443 compatibility.

## Quick Start
```bash
npm install
npm run dev
```

## Deploy to Cloudflare Pages
1. Push this folder to a private GitHub repository.
2. In **Cloudflare Dashboard -> Workers & Pages -> Create -> Pages -> Connect to Git**, select your repo.
3. Set Build Command: `npm run build` and Output Directory: `dist`.
4. Add your custom campaign domain under **Custom Domains** (SSL & global CDN are provisioned automatically).
