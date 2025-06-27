import React from 'react';
import { Link } from 'react-router-dom';
import './HomePage.css';

const HomePage: React.FC = () => {
  return (
    <div className="home-page">
      <h1>スポーツデータベース</h1>
      <p>見たいスポーツを選択してください</p>
      <div className="sports-buttons">
        <Link to="/baseball" className="sport-btn baseball">
          野球（MLB・NPB）
        </Link>
        <button className="sport-btn basketball" disabled>
          バスケットボール（NBA）
        </button>
        <button className="sport-btn football" disabled>
          アメリカンフットボール（NFL）
        </button>
      </div>
    </div>
  );
};

export default HomePage;
