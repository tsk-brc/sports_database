import axios from 'axios';
import type {
  HomeData,
  BaseballPlayerData,
  NBAPlayerData,
  NFLPlayerData,
  TennisPlayerData,
  Player,
} from '../types';

const API_BASE_URL = 'http://localhost:3000';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const homeApi = {
  getHomeData: async (): Promise<HomeData> => {
    const response = await api.get('/');
    return response.data;
  },
};

export const baseballApi = {
  // MLBとNPBの選手データを取得
  getBaseballData: async (): Promise<BaseballPlayerData> => {
    const response = await api.get('/api/baseball');
    return response.data;
  },

  // 特定の選手の詳細データを取得
  getPlayerDetails: async (playerId: number): Promise<Player> => {
    const response = await api.get(`/api/players/${playerId}`);
    return response.data;
  },

  // 選手識別子で関連する選手を取得
  getRelatedPlayers: async (playerIdentifier: string): Promise<Player[]> => {
    const response = await api.get(`/api/players/related/${playerIdentifier}`);
    return response.data;
  },
};

export const nbaApi = {
  // NBAとB.LEAGUEの選手データを取得
  getBasketballData: async (): Promise<NBAPlayerData> => {
    const response = await api.get('/api/basketball');
    return response.data;
  },

  // 特定の選手の詳細データを取得
  getPlayerDetails: async (playerId: number): Promise<Player> => {
    const response = await api.get(`/api/players/${playerId}`);
    return response.data;
  },

  // 選手識別子で関連する選手を取得
  getRelatedPlayers: async (playerIdentifier: string): Promise<Player[]> => {
    const response = await api.get(`/api/players/related/${playerIdentifier}`);
    return response.data;
  },
};

export const nflApi = {
  // NFLの選手データを取得
  getFootballData: async (): Promise<NFLPlayerData> => {
    const response = await api.get('/api/football');
    return response.data;
  },

  // 特定の選手の詳細データを取得
  getPlayerDetails: async (playerId: number): Promise<Player> => {
    const response = await api.get(`/api/players/${playerId}`);
    return response.data;
  },

  // 選手識別子で関連する選手を取得
  getRelatedPlayers: async (playerIdentifier: string): Promise<Player[]> => {
    const response = await api.get(`/api/players/related/${playerIdentifier}`);
    return response.data;
  },
};

export const tennisApi = {
  // ATPとWTAの選手データを取得
  getTennisData: async (): Promise<TennisPlayerData> => {
    const response = await api.get('/api/tennis');
    return response.data;
  },

  // 特定の選手の詳細データを取得
  getPlayerDetails: async (playerId: number): Promise<Player> => {
    const response = await api.get(`/api/players/${playerId}`);
    return response.data;
  },

  // 選手識別子で関連する選手を取得
  getRelatedPlayers: async (playerIdentifier: string): Promise<Player[]> => {
    const response = await api.get(`/api/players/related/${playerIdentifier}`);
    return response.data;
  },
};
