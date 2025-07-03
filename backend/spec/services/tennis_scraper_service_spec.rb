require 'rails_helper'

RSpec.describe TennisScraperService do
  let(:service) { described_class.new }
  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }
  let(:atp_sport) { create(:sport, code: 'ATP', name: 'Association of Tennis Professionals') }
  let(:atp_team) { create(:team, sport: atp_sport, name: 'ATP Tour') }

  before do
    wta_sport
    wta_team
    atp_sport
    atp_team
  end

  describe '#scrape_wta_rankings' do
    context 'when scraping is successful' do
      let(:mock_html) do
        <<~HTML
          <table>
            <tr>
              <td>1</td>
              <td><a href="#">Aryna Sabalenka</a></td>
              <td>BLR</td>
              <td>1998-05-05</td>
            </tr>
            <tr>
              <td>2</td>
              <td><a href="#">Coco Gauff</a></td>
              <td>USA</td>
              <td>2004-03-13</td>
            </tr>
          </table>
        HTML
      end

      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: mock_html)
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success result with scraped data' do
        result = service.scrape_wta_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(2)
        expect(result[:saved_count]).to eq(2)
        expect(result[:last_updated]).to be_present
      end

      it 'creates Aryna Sabalenka with correct attributes' do
        service.scrape_wta_rankings
        player1 = Player.find_by(name: 'Aryna Sabalenka')
        expect(player1).to be_present
        expect(player1.sport).to eq(wta_sport)
        expect(player1.position).to eq('Singles')
        expect(player1.birth_date).to eq(Date.parse('1998-05-05'))
        expect(player1.player_identifier).to eq('aryna-sabalenka-blr')
      end

      it 'creates Coco Gauff with correct attributes' do
        service.scrape_wta_rankings
        player2 = Player.find_by(name: 'Coco Gauff')
        expect(player2).to be_present
        expect(player2.sport).to eq(wta_sport)
        expect(player2.position).to eq('Singles')
        expect(player2.birth_date).to eq(Date.parse('2004-03-13'))
        expect(player2.player_identifier).to eq('coco-gauff-usa')
      end

      it 'creates PlayerTeam associations' do
        service.scrape_wta_rankings
        player1 = Player.find_by(name: 'Aryna Sabalenka')
        player2 = Player.find_by(name: 'Coco Gauff')
        expect(PlayerTeam.exists?(player: player1, team: wta_team)).to be true
        expect(PlayerTeam.exists?(player: player2, team: wta_team)).to be true
      end

      it 'handles duplicate players gracefully' do
        # First scrape
        service.scrape_wta_rankings
        # Second scrape with same data
        result = service.scrape_wta_rankings
        expect(result[:success]).to be true
        expect(result[:saved_count]).to eq(2) # Should still return 2 as it updates existing records
        expect(Player.count).to eq(2) # Should not create duplicate players
      end
    end

    context 'when HTTP request fails' do
      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: false, code: 404, message: 'Not Found')
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns error result' do
        result = service.scrape_wta_rankings

        expect(result[:success]).to be false
        expect(result[:error]).to include('Failed to fetch page')
      end
    end

    context 'when parsing fails' do
      let(:invalid_html) { '<invalid>html</invalid>' }

      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: invalid_html)
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success with zero scraped count' do
        result = service.scrape_wta_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(0)
        expect(result[:saved_count]).to eq(0)
      end
    end

    context 'when WTA sport does not exist' do
      before do
        Sport.where(code: 'WTA').destroy_all
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: '<table><tr><td>1</td><td><a href="#">Test Player</a></td><td>USA</td><td>1990-01-01</td></tr></table>')
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success with zero saved count' do
        result = service.scrape_wta_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(1)
        expect(result[:saved_count]).to eq(0)
      end
    end
  end

  describe '#scrape_atp_rankings' do
    context 'when scraping is successful' do
      let(:mock_html) do
        <<~HTML
          <table>
            <tr>
              <td>1</td>
              <td><a href="#">Jannik Sinner</a></td>
              <td>ITA</td>
              <td>2001-08-16</td>
            </tr>
            <tr>
              <td>2</td>
              <td><a href="#">Carlos Alcaraz</a></td>
              <td>ESP</td>
              <td>2003-05-05</td>
            </tr>
          </table>
        HTML
      end

      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: mock_html)
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success result with scraped data' do
        result = service.scrape_atp_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(2)
        expect(result[:saved_count]).to eq(2)
        expect(result[:last_updated]).to be_present
      end

      it 'creates Jannik Sinner with correct attributes' do
        service.scrape_atp_rankings
        player1 = Player.find_by(name: 'Jannik Sinner')
        expect(player1).to be_present
        expect(player1.sport).to eq(atp_sport)
        expect(player1.position).to eq('Singles')
        expect(player1.birth_date).to eq(Date.parse('2001-08-16'))
        expect(player1.player_identifier).to eq('jannik-sinner-ita')
      end

      it 'creates Carlos Alcaraz with correct attributes' do
        service.scrape_atp_rankings
        player2 = Player.find_by(name: 'Carlos Alcaraz')
        expect(player2).to be_present
        expect(player2.sport).to eq(atp_sport)
        expect(player2.position).to eq('Singles')
        expect(player2.birth_date).to eq(Date.parse('2003-05-05'))
        expect(player2.player_identifier).to eq('carlos-alcaraz-esp')
      end

      it 'creates PlayerTeam associations' do
        service.scrape_atp_rankings
        player1 = Player.find_by(name: 'Jannik Sinner')
        player2 = Player.find_by(name: 'Carlos Alcaraz')
        expect(PlayerTeam.exists?(player: player1, team: atp_team)).to be true
        expect(PlayerTeam.exists?(player: player2, team: atp_team)).to be true
      end

      it 'handles duplicate players gracefully' do
        # First scrape
        service.scrape_atp_rankings
        # Second scrape with same data
        result = service.scrape_atp_rankings
        expect(result[:success]).to be true
        expect(result[:saved_count]).to eq(2) # Should still return 2 as it updates existing records
        expect(Player.count).to eq(2) # Should not create duplicate players
      end
    end

    context 'when HTTP request fails' do
      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: false, code: 404, message: 'Not Found')
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns error result' do
        result = service.scrape_atp_rankings

        expect(result[:success]).to be false
        expect(result[:error]).to include('Failed to fetch page')
      end
    end

    context 'when parsing fails' do
      let(:invalid_html) { '<invalid>html</invalid>' }

      before do
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: invalid_html)
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success with zero scraped count' do
        result = service.scrape_atp_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(0)
        expect(result[:saved_count]).to eq(0)
      end
    end

    context 'when ATP sport does not exist' do
      before do
        Sport.where(code: 'ATP').destroy_all
        response_double = instance_double(Net::HTTPResponse, is_a?: true, body: '<table><tr><td>1</td><td><a href="#">Test Player</a></td><td>USA</td><td>1990-01-01</td></tr></table>')
        allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      end

      it 'returns success with zero saved count' do
        result = service.scrape_atp_rankings

        expect(result[:success]).to be true
        expect(result[:scraped_count]).to eq(1)
        expect(result[:saved_count]).to eq(0)
      end
    end
  end

  describe '#extract_rankings' do
    let(:doc) { Nokogiri::HTML(mock_html) }
    let(:mock_html) do
      <<~HTML
        <table>
          <tr>
            <td>1</td>
            <td><a href="#">Aryna Sabalenka</a></td>
            <td>BLR</td>
            <td>1998-05-05</td>
          </tr>
          <tr>
            <td>invalid</td>
            <td><a href="#">Invalid Rank</a></td>
            <td>USA</td>
            <td>1990-01-01</td>
          </tr>
          <tr>
            <td>2</td>
            <td></td>
            <td>USA</td>
            <td>1990-01-01</td>
          </tr>
          <tr>
            <td>3</td>
            <td><a href="#">Valid Player</a></td>
            <td>USA</td>
            <td>invalid-date</td>
          </tr>
        </table>
      HTML
    end

    it 'extracts valid rankings' do
      rankings = service.send(:extract_rankings, doc)
      expect(rankings.length).to eq(1)
      expect(rankings.first[:rank]).to eq(1)
      expect(rankings.first[:name]).to eq('Aryna Sabalenka')
    end

    it 'extracts correct country and birth_date' do
      rankings = service.send(:extract_rankings, doc)
      expect(rankings.first[:country]).to eq('BLR')
      expect(rankings.first[:birth_date]).to eq(Date.parse('1998-05-05'))
    end

    it 'extracts correct player_identifier' do
      rankings = service.send(:extract_rankings, doc)
      expect(rankings.first[:player_identifier]).to eq('aryna-sabalenka-blr')
    end
  end

  describe '#parse_birthdate' do
    it 'parses valid dates' do
      expect(service.send(:parse_birthdate, '1998-05-05')).to eq(Date.parse('1998-05-05'))
      expect(service.send(:parse_birthdate, '2004-03-13')).to eq(Date.parse('2004-03-13'))
    end

    it 'returns nil for invalid dates' do
      expect(service.send(:parse_birthdate, 'invalid-date')).to be_nil
      expect(service.send(:parse_birthdate, '1998/13/45')).to be_nil
    end
  end

  describe '#generate_player_identifier' do
    it 'generates correct identifiers' do
      expect(service.send(:generate_player_identifier, 'Aryna Sabalenka', 'BLR')).to eq('aryna-sabalenka-blr')
      expect(service.send(:generate_player_identifier, 'Coco Gauff', 'USA')).to eq('coco-gauff-usa')
      expect(service.send(:generate_player_identifier, 'Jannik Sinner', 'ITA')).to eq('jannik-sinner-ita')
    end

    it 'handles multiple spaces in names' do
      expect(service.send(:generate_player_identifier, 'Maria  Sharapova', 'RUS')).to eq('maria-sharapova-rus')
    end
  end

  describe '#save_rankings_to_database' do
    let(:rankings_data) do
      [
        {
          rank: 1,
          name: 'Aryna Sabalenka',
          country: 'BLR',
          birth_date: Date.parse('1998-05-05'),
          player_identifier: 'aryna-sabalenka-blr',
        },
        {
          rank: 2,
          name: 'Coco Gauff',
          country: 'USA',
          birth_date: Date.parse('2004-03-13'),
          player_identifier: 'coco-gauff-usa',
        },
      ]
    end

    it 'saves players and creates associations' do
      saved_count = service.send(:save_rankings_to_database, rankings_data, 'WTA')

      expect(saved_count).to eq(2)
      expect(Player.count).to eq(2)
      expect(PlayerTeam.count).to eq(2)
    end

    it 'updates existing players' do
      # Create existing player
      existing_player = create(:player,
        name: 'Aryna Sabalenka',
        sport: wta_sport,
        player_identifier: 'aryna-sabalenka-blr'
      )

      saved_count = service.send(:save_rankings_to_database, rankings_data, 'WTA')

      expect(saved_count).to eq(2)
      expect(Player.count).to eq(2) # Should not create duplicate
      expect(existing_player.reload.name).to eq('Aryna Sabalenka')
    end
  end

  describe '#update_player_ranking' do
    let!(:sport) { wta_sport }
    let!(:team) { wta_team }
    let!(:player) { create(:player, sport: sport, name: 'Test Player') }
    let(:player_team) { PlayerTeam.create!(player: player, team: team, start_date: Date.new(Time.current.year, 1, 1), end_date: nil) }

    before do
      create(:player_team, player: player, team: team, start_date: Date.new(2020, 1, 1), end_date: Date.new(2030, 12, 31))
    end

    it 'creates YearlyRecord with ranking data' do
      expect { service.send(:update_player_ranking, player, 5) }.not_to raise_error
      record = YearlyRecord.find_by(player: player, team: team, sport: sport, year: Time.current.year)
      expect(record).to be_present
    end

    it 'updates existing YearlyRecord' do
      existing_record = create(:yearly_record,
        player: player,
        team: team,
        sport: sport,
        year: Time.current.year,
        stats: { 'wta_ranking' => 10 }
      )

      expect { service.send(:update_player_ranking, player, 15) }.not_to raise_error
      existing_record.reload
      expect(existing_record.stats['wta_ranking']).to eq(15)
    end

    context 'with ATP player' do
      let(:atp_player) { create(:player, sport: atp_sport, name: 'ATP Player') }

      before do
        create(:player_team, player: atp_player, team: atp_team, start_date: Date.new(2020, 1, 1), end_date: Date.new(2030, 12, 31))
      end

      it 'creates yearly record with ATP ranking' do
        service.send(:update_player_ranking, atp_player, 3)
        record = YearlyRecord.find_by(player: atp_player, team: atp_team, sport: atp_sport, year: Time.current.year)
        expect(record).to be_present
        expect(record.stats['atp_ranking']).to eq(3)
        expect(record.stats['ranking_date']).to eq(Time.current.to_date.to_s)
      end
    end
  end

  describe '#create_player_team_association' do
    let(:player) { create(:player, sport: wta_sport, name: 'Test Player') }
    let(:team) { wta_team }

    it 'creates PlayerTeam association' do
      service.send(:create_player_team_association, player, team)
      expect(PlayerTeam.exists?(player: player, team: team)).to be true
    end

    it 'does not create duplicate associations' do
      service.send(:create_player_team_association, player, team)
      service.send(:create_player_team_association, player, team)
      expect(PlayerTeam.where(player: player, team: team).count).to eq(1)
    end
  end
end
