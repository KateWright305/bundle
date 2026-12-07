class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # :items must come first, because :donations goes through :items
  has_many :items

  validates :first_name, presence: true
  has_many :donations, through: :items
end
