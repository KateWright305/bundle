class CategoryRecipient < ApplicationRecord
  belongs_to :category
  belongs_to :recipient
end
