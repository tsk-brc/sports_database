import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import HomePage from './components/HomePage';
import BaseballPage from './components/BaseballPage';
import BasketballPage from './components/BasketballPage';
import FootballPage from './components/FootballPage';
import TennisPage from './components/TennisPage';
import './App.css';

function App() {
  return (
    <Router>
      <div className="App">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/baseball" element={<BaseballPage />} />
          <Route path="/basketball" element={<BasketballPage />} />
          <Route path="/football" element={<FootballPage />} />
          <Route path="/tennis" element={<TennisPage />} />
        </Routes>
      </div>
    </Router>
  );
}

export default App;
