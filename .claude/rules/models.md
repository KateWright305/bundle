---
paths:
  - "app/models/**/*.rb"
---

# Models

- A model should contain associations, validations, and (only if needed) small, clearly named instance methods. Order them in that sequence.
- Associations: use the standard `belongs_to`, `has_many`, `has_one`, and `has_many :through`, with `dependent: :destroy` where child records shouldn't outlive their parent. Avoid polymorphic associations, single-table inheritance, and self-referential associations unless the feature truly can't be built without them, and explain why first.
- Validations: use the built-in validators (`presence`, `uniqueness`, `length`, `numericality`, `inclusion`, `format`). No custom validator classes.
- Model callbacks (`before_validation`, `before_save`, `after_create`, etc.) are allowed, but they run code that students can't see from the controller, so every time you use one you must explain it explicitly: in a short comment above the callback (and in your reply), say which lifecycle event triggers it, when it runs relative to validation and saving, what it changes, and which controller actions will cause it to run. Keep the callback method small and private.
- Queries: use plain Active Record (`where`, `order`, `find`, `find_by`, `limit`, association calls like `@restaurant.reviews`). No raw SQL, no `joins`/`includes` chains unless needed, and no `scope` lambdas or class-method query builders; write the query where it's used.
- No concerns, `enum`, `delegate`, or metaprogramming in models.
