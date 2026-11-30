---
paths:
  - "config/routes.rb"
---

# Routes

- Use `resources` with an explicit `only:` list that matches the actions the controller actually has: `resources :restaurants, only: [:index, :show, :new, :create]`. Don't declare routes for actions that don't exist.
- Nest at most one level deep, and only for the actions that need the parent's id (usually `new` and `create`). Keep the other actions un-nested:
  ```ruby
  resources :restaurants, only: [:index, :show] do
    resources :reviews, only: [:new, :create]
  end
  resources :reviews, only: [:destroy]
  ```
- Custom routes: only when a feature doesn't fit the 7 CRUD actions. Use a `member` (needs an id, e.g. `/restaurants/:id/favorite`) or `collection` (no id, e.g. `/restaurants/top`) block inside `resources`, and explain in your reply which one you chose and why.
- No `namespace`, `scope`, routing `concern`s, constraints, `match`, or catch-all routes.
- Leave `devise_for :users`, the `root` route, and the `/up` health check in place.
- After changing routes, run `bin/rails routes -g <resource>` and mention the path helper names it generates (e.g. `restaurant_reviews_path`), so students can connect the route to the helpers used in controllers and views.
