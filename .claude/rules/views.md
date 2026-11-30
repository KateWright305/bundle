---
paths:
  - "app/views/**/*"
  - "app/helpers/**/*.rb"
  - "app/assets/stylesheets/**/*.scss"
---

# Views

- Plain ERB with one view per action (`app/views/restaurants/index.html.erb`, etc.). Keep Ruby in views to displaying data, simple loops (`@restaurants.each do |restaurant|`), and simple `if`/`else` (e.g. `if user_signed_in?`). Queries and calculations belong in the controller, not the view.
- Links and buttons use `link_to` / `button_to` with explicit path helpers (`link_to "Edit", edit_restaurant_path(@restaurant)`). For deletes, use `data: { turbo_method: :delete, turbo_confirm: "Are you sure?" }`.
- Forms use `simple_form_for` (e.g. `simple_form_for(@restaurant)`, or `simple_form_for([@restaurant, @review])` for nested resources) with `f.input` / `f.association` / `f.button :submit`. Don't use `form_with` or hand-written form tags. Simple Form uses the Bootstrap wrapper (`config/initializers/simple_form_bootstrap.rb`).
- Partials are fine for repeated markup (e.g. a card), and they may use instance variables set by the controller. When a partial is rendered somewhere those instance variables won't exist (e.g. from a Stimulus/AJAX request or a different controller), pass the data as locals instead (`render "restaurants/card", restaurant: restaurant`) and explain in your reply why locals are needed there.
- Collection/object rendering shorthand (`render @restaurants`) is allowed, but it infers the partial name from the model, so always add an ERB comment directly above it showing the explicit equivalent:
  ```erb
  <%# Same as: @restaurants.each { |restaurant| render "restaurants/restaurant", restaurant: restaurant } %>
  <%= render @restaurants %>
  ```
- Turbo: by default, don't use Turbo Frames or Turbo Streams; build features with normal page loads and redirects. Turbo Drive (already on) and the `turbo_method`/`turbo_confirm` link attributes above are fine. Only reach for Frames/Streams when the student asks for something they are genuinely a good fit for (e.g. updating part of a page without a reload). Even then, suggest it sparingly: offer it as an option with a short explanation of what it does, and wait for the student to choose it, unless they specifically asked for Turbo.
- JavaScript in views goes through Stimulus only (see `.claude/rules/stimulus.md`).
- The layout renders `shared/_navbar` and `shared/_flashes` on every page. Devise views are already generated under `app/views/devise/` for customization.

## View helpers

Students have only met these briefly, so don't add them pre-emptively. When display logic starts creeping into a view (nested conditionals, formatting repeated across views, long expressions inside `<%= %>`), treat it as a teaching moment: explain why moving it into a helper method makes the view easier to read, reuse, and test, then show the before/after. Keep helpers small, with clear names, in `app/helpers/application_helper.rb` or a matching `app/helpers/<resource>_helper.rb` (the generators are configured not to create helper files, so create the file by hand).

## Styling

- Use Bootstrap classes first. For custom CSS, add a partial in `app/assets/stylesheets/components/` or `pages/` and import it in that folder's `_index.scss`. No inline `style=""` attributes or `<style>` tags.
- The asset pipeline is **Sprockets + sassc-rails, not Propshaft**. Stylesheets are SCSS rooted at `app/assets/stylesheets/application.scss`, which imports `config/` (fonts, colors, Bootstrap variable overrides) before Bootstrap and Font Awesome, then `components/_index.scss` and `pages/_index.scss`. New partials must be added to the matching `_index.scss` to be compiled.
