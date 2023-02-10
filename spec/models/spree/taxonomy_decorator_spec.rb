require 'spec_helper'

RSpec.describe Spree::Taxonomy, type: :model do
  describe 'after_save callback' do
    it 'updates the root of the taxonomy' do
      root = create(:taxon)
      taxonomy = create(:taxonomy, position: 1, root: root)

      expect { taxonomy.update(position: 2) }.to change { root.updated_at }
    end
  end
end
