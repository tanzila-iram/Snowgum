FactoryBot.define do
  factory :slide, class: 'Spree::Slide' do
    image { create(:image).attachment.blob }
    name { 'Test Slide' }
  end
end
