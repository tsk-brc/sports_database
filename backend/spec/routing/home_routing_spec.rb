require 'rails_helper'

RSpec.describe 'Home routing', type: :routing do
  it 'routes root to home#index' do
    expect(get: '/').to route_to('home#index')
  end

  it 'routes /home to home#index' do
    expect(get: '/home').not_to be_routable
  end
end
