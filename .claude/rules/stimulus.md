---
paths:
  - "app/javascript/**/*.js"
  - "config/importmap.rb"
---

# Stimulus & JavaScript

- Default to plain Rails (links, forms, redirects). Only add JavaScript when the feature needs behavior in the browser without a page load (e.g. toggling an element, live character count, showing a preview).
- Create controllers with `bin/rails generate stimulus <name>`, which makes `app/javascript/controllers/<name>_controller.js`. Controllers are registered automatically (`controllers/index.js` eager-loads the folder), so don't edit `index.js` by hand.
- One small controller per behavior, named after what it does (`toggle_controller.js`, `character_counter_controller.js`). Keep the `export default class extends Controller` shape from `hello_controller.js`.
- Use only the core Stimulus features: `connect()`, `static targets`, `static values`, and action methods. Use targets (`this.buttonTarget`) instead of `document.querySelector`. No outlets, the `classes` API, custom events, or inheritance between controllers.
- Every time you add or change a controller, explain the wiring between the HTML and the JS: which element has `data-controller="..."`, which elements have `data-<controller>-target="..."`, what each `data-action="event->controller#method"` does, and any `data-<controller>-<name>-value` attributes. Use the same names in the explanation as in the code.
- Fetching from the server (AJAX): use `fetch` with `Accept` set to the format you need and the CSRF token (`document.querySelector('meta[name="csrf-token"]').content`) in the `X-CSRF-Token` header for non-GET requests. On the Rails side, respond from a normal controller action (e.g. `render partial: "reviews/review", locals: { review: @review }, formats: [:html]`) and explain why the partial needs locals here (see `.claude/rules/views.md`). Offer this sparingly, like Turbo, and explain the request/response flow step by step.
- Plain modern JavaScript (`const`/`let`, arrow functions, template literals). No jQuery, inline `<script>` tags, or `onclick=` attributes.

## Importmap

- JavaScript uses **importmap (no Node/bundler)**. Pins live in `config/importmap.rb`. Bootstrap JS and Popper are pinned and imported in `app/javascript/application.js` (`app/assets/config/manifest.js` and `config/initializers/assets.rb` link `bootstrap.min.js`/`popper.js` for this).
- Third-party JS libraries: only when asked or clearly needed. Pin them with `bin/importmap pin <package>` (no npm/yarn) and explain what was added to `config/importmap.rb`.
