import { useState, useEffect } from 'react';
import type { HomeData, Sport } from '../types';
import { homeApi } from '../services/api';
import './HomePage.css';

const HomePage = () => {
  const [data, setData] = useState<HomeData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const homeData = await homeApi.getHomeData();
        setData(homeData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching home data:', err);
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  const getSportIcon = (sportName: string): string => {
    const name = sportName.toLowerCase();
    if (name.includes('baseball')) return '⚾';
    if (name.includes('basketball')) return '🏀';
    if (name.includes('football')) return '🏈';
    if (name.includes('soccer')) return '⚽';
    return '🏆';
  };

  if (loading) {
    return (
      <div className="loading">
        <div className="loading-spinner"></div>
        <p>読み込み中...</p>
      </div>
    );
  }

  if (error) {
    return (
      <div className="error">
        <h2>エラー</h2>
        <p>{error}</p>
      </div>
    );
  }

  if (!data) {
    return <div className="error">データが見つかりません</div>;
  }

  return (
    <div className="home-container">
      {/* Hero Section */}
      <section className="hero">
        <div className="hero-content">
          <h1 className="hero-title">Sports Database</h1>
          <p className="hero-subtitle">Comprehensive sports statistics and player management system</p>
          <div className="hero-stats">
            <div className="stat-card">
              <span className="stat-number">{data.statistics.players_count}</span>
              <span className="stat-label">Players</span>
            </div>
            <div className="stat-card">
              <span className="stat-number">{data.statistics.teams_count}</span>
              <span className="stat-label">Teams</span>
            </div>
            <div className="stat-card">
              <span className="stat-number">{data.statistics.daily_records_count}</span>
              <span className="stat-label">Daily Records</span>
            </div>
            <div className="stat-card">
              <span className="stat-number">{data.statistics.yearly_records_count}</span>
              <span className="stat-label">Yearly Records</span>
            </div>
          </div>
        </div>
      </section>

      {/* Sports Section */}
      <section className="sports-section">
        <div className="container">
          <h2 className="section-title">Supported Sports</h2>
          <div className="sports-grid">
            {data.sports.map((sport) => (
              <div key={sport.id} className="sport-card">
                <div className="sport-icon">
                  <span className="icon">{getSportIcon(sport.name)}</span>
                </div>
                <h3 className="sport-name">{sport.name}</h3>
                <p className="sport-description">
                  {sport.description || `Professional ${sport.name} statistics and records`}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section className="features-section">
        <div className="container">
          <h2 className="section-title">Features</h2>
          <div className="features-grid">
            <div className="feature-card">
              <div className="feature-icon">📊</div>
              <h3>Comprehensive Statistics</h3>
              <p>Track detailed player and team statistics with daily and yearly records</p>
            </div>
            <div className="feature-card">
              <div className="feature-icon">👥</div>
              <h3>Player Management</h3>
              <p>Manage player profiles, team associations, and career statistics</p>
            </div>
            <div className="feature-card">
              <div className="feature-icon">🏟️</div>
              <h3>Team Tracking</h3>
              <p>Monitor team performance and roster changes over time</p>
            </div>
            <div className="feature-card">
              <div className="feature-icon">📈</div>
              <h3>Performance Analytics</h3>
              <p>Analyze trends and performance patterns across seasons</p>
            </div>
          </div>
        </div>
      </section>

      {/* Quick Actions */}
      <section className="actions-section">
        <div className="container">
          <h2 className="section-title">Quick Actions</h2>
          <div className="actions-grid">
            <a href="#" className="action-card">
              <div className="action-icon">➕</div>
              <h3>Add Player</h3>
              <p>Register a new player to the database</p>
            </a>
            <a href="#" className="action-card">
              <div className="action-icon">🏢</div>
              <h3>Add Team</h3>
              <p>Create a new team entry</p>
            </a>
            <a href="#" className="action-card">
              <div className="action-icon">📝</div>
              <h3>Record Stats</h3>
              <p>Enter daily or yearly statistics</p>
            </a>
            <a href="#" className="action-card">
              <div className="action-icon">🔍</div>
              <h3>Search</h3>
              <p>Find players, teams, or records</p>
            </a>
          </div>
        </div>
      </section>
    </div>
  );
};

export default HomePage; 