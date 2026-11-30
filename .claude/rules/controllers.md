---
paths:
  - "app/controllers/**/*.rb"
---

# Controllers

- Stick to the 7 standard CRUD actions (`index`, `show`, `new`, `create`, `edit`, `update`, `destroy`) with `resources` routes. Only add a custom action or nested route when the feature really needs it, and explain why.
- `before_action` callbacks are fine, e.g. `before_action :set_restaurant, only: [:show, :edit, :update, :destroy]` with a private `set_restaurant` method.
- No model inference: always name the model explicitly. Write `Restaurant.find(params[:id])`, not code that works out the model from the controller name (`controller_name.classify.constantize`, generic `resource` helpers, etc.). Redirect shorthand like `redirect_to @restaurant` is fine.
- Keep the familiar `create`/`update` shape: build or update the record, `if save` → `redirect_to`, `else` → `render :new, status: :unprocessable_content` (or `:edit`). Older tutorials write `:unprocessable_entity`; it's the same 422 status under its old name, which Rack now deprecates. If the student's code already uses the old name, mention the rename rather than silently changing it.
- Use strong params in a private method at the bottom of the controller, e.g. `params.expect(restaurant: [:name, :address])`.
- Avoid other complexity: no `respond_to`/JSON branches, no concerns, no service objects, no metaprogramming.
- Keep actions short. If an action is growing, simplify it rather than extracting it into abstractions.
