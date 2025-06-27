import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import HomePage from './components/HomePage';
import BaseballPage from './components/BaseballPage';
import './App.css';

function App() {
  return (
    <Router>
      <div className="App">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/baseball" element={<BaseballPage />} />
          {/* 今後追加予定: NBA, NFL */}
          {/* <Route path="/nba" element={<BasketballPage />} /> */}
          {/* <Route path="/nfl" element={<FootballPage />} /> */}
        </Routes>
      </div>
    </Router>
  );
}

export default App;
