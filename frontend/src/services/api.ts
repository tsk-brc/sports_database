import axios from 'axios';
import type { HomeData } from '../types';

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