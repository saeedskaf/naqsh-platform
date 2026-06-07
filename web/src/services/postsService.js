import api from './api';

export const postsService = {
  // Get posts with pagination and filtering
  // Matches: Environment.postsEndpoint with query params
  getPosts: async (page = 1, perPage = 10, type = null) => {
    try {
      const params = {
        page: page,
        page_size: perPage,
        type: type,
      };

      const response = await api.get('/posts/', { params });
      console.log('Final URL:', response.request?.responseURL);

      return response.data;
    } catch (error) {
      console.error('Error fetching posts:', error);
      throw error.response?.data?.message || error.message || 'حدث خطأ أثناء تحميل المنشورات';
    }
  },

  // Get single post by ID
  // Matches: ${Environment.postsEndpoint}$postId/
  getPostById: async (postId) => {
    try {
      const response = await api.get(`/posts/${postId}/`);

      // Response structure matches Post model with all fields
      return response.data;
    } catch (error) {
      console.error('Error fetching post:', error);
      throw error.response?.data?.message || error.message || 'حدث خطأ أثناء تحميل المنشور';
    }
  },

  // Add new post (requires authentication)
  // Matches: POST to Environment.postsEndpoint with Bearer token
  // Exactly mirrors the Flutter addPost implementation
  addPost: async ({
    title,
    shortDescription,
    content,
    address,
    eventDate,
    category,
    images = []
  }) => {
    try {
      // Convert images to base64 strings (matching Flutter's base64Encode)
      const encodedImages = [];

      if (images && images.length > 0) {
        for (const image of images) {
          const base64 = await convertImageToBase64(image);
          encodedImages.push(base64);
        }
      }

      // Payload structure exactly matches Flutter's jsonEncode body
      const payload = {
        title: title,
        short_description: shortDescription,
        content: content,
        address: address,
        event_date: eventDate,
        category: category,
        images: encodedImages,
        is_published: false,
      };

      // The api instance already handles:
      // - Content-Type: application/json
      // - Authorization: Bearer token
      // So this matches Flutter's http.post with headers
      const response = await api.post('/posts/', payload);

      // Success: status code 201 (handled by axios automatically)
      console.log('Post added successfully:', response.data);
      return response.data;
    } catch (error) {
      console.error('Error adding post:', error);

      // Detailed error handling matching Flutter's exception structure
      const errorMessage = error.response?.data?.message
        || error.response?.data?.error
        || error.message
        || 'حدث خطأ أثناء إضافة المنشور';

      throw new Error(errorMessage);
    }
  },
};

// Helper function to convert File/Blob to base64 string
// Matches Flutter's base64Encode(bytes) functionality
const convertImageToBase64 = (file) => {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();

    reader.onload = () => {
      // Remove the data URL prefix (e.g., "data:image/jpeg;base64,")
      // This gives us the pure base64 string matching Flutter's output
      const base64String = reader.result.split(',')[1];
      resolve(base64String);
    };

    reader.onerror = (error) => {
      console.error('Error reading file:', error);
      reject(new Error('فشل قراءة الصورة'));
    };

    // Read as data URL, then extract base64 part
    reader.readAsDataURL(file);
  });
};