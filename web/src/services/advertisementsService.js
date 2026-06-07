import api from './api';

export const advertisementsService = {
  getAdvertisements: async () => {
    try {
      const response = await api.get('/core/gold-advert/');

      return response.data;

    } catch (error) {
      console.error('Error fetching advertisements:', error);
      return [];
    }
  },
};
