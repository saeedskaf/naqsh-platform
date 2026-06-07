# Naqsh — Web Client

The responsive, Arabic-first (RTL) web client for **Naqsh**, built with React 18, Vite, and Tailwind CSS. It consumes the shared Naqsh REST API. See the [root README](../README.md) for the full project overview.

## Tech stack

- **React 18** + **React Router 6** (SPA)
- **Vite 5** (dev server & build)
- **Tailwind CSS** with the Cairo font
- **Axios** for HTTP, **date-fns** for dates, **lucide-react** for icons

## Getting started

```bash
npm install
cp .env.example .env      # optional — the default API URL works out of the box
npm run dev               # http://localhost:3000 (opens automatically)
```

### Scripts

| Command | Description |
| --- | --- |
| `npm run dev` | Start the Vite dev server on port 3000 |
| `npm run build` | Build for production into `dist/` |
| `npm run preview` | Preview the production build locally |

## Configuration

Only `VITE_`-prefixed variables are exposed to the client bundle.

| Variable | Default | Description |
| --- | --- | --- |
| `VITE_API_BASE_URL` | `https://backend.naqshalibtikar.com` | Base URL of the Naqsh REST API |

The base URL is read in [`src/services/api.js`](src/services/api.js) and falls back to the production API when unset, so the app runs with no configuration.

## Structure

```
src/
├── pages/         # Routed screens (Home, Login, Posts, PostDetail, About, …)
├── components/    # Reusable UI (PostWidget, AppDrawer, modals, loaders)
├── services/      # Axios API clients (api, postsService, userService, ads)
├── context/       # AuthContext (auth state + token)
└── utils/         # dateFormatter, validators
```

The single Axios instance in `services/api.js` attaches the bearer token from `localStorage` to every request and redirects to `/login` on a `401`.

## Deployment

`npm run build` produces a static bundle in `dist/`. The included [`.htaccess`](.htaccess) rewrites all routes to `index.html` for SPA client-side routing on Apache hosts.
