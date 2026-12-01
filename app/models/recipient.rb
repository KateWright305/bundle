class Recipient < ApplicationRecord
  has_many :donations
  has_many :items, through: :donations

  has_many :category_recipients, dependent: :destroy
  has_many :categories, through: :category_recipients

  validates :title, :address, :categories, presence: true
end
