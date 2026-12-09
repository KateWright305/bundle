module PagesHelper
  # Placeholder partners: each one has a name, a short description, a website and a Font Awesome icon.
  # To add a partner, add one more hash to this list.
  PARTNERS = [
    { name: "Community Closet", icon: "fa-shirt", website: "#",
      description: "Gives clean, good-quality clothes to people who need them." },
    { name: "Book Nook", icon: "fa-book-open", website: "#",
      description: "Shares books and toys with local families and schools." },
    { name: "Home Again", icon: "fa-couch", website: "#",
      description: "Furnishes homes for people starting over." },
    { name: "Kitchen Table", icon: "fa-utensils", website: "#",
      description: "Provides kitchen items and small appliances to neighbours in need." },
    { name: "Green Cycle", icon: "fa-bicycle", website: "#",
      description: "Repairs and gives bikes to people in the neighbourhood." }
  ].freeze

  # Picks 3 different partners at random, so the homepage shows other ones on each visit.
  def random_partners
    PARTNERS.sample(3)
  end
end
