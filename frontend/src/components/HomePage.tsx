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
        <Link to="/basketball" className="sport-btn basketball">
          バスケットボール（NBA・B.LEAGUE）
        </Link>
        <Link to="/football" className="sport-btn football">
          アメリカンフットボール（NFL）
        </Link>
        <Link to="/tennis" className="sport-btn tennis">
          テニス（ATP・WTA）
        </Link>
      </div>
    </div>
  );
};

export default HomePage;
