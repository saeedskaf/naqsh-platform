import api from './api';

export const userService = {
  // Login
  // Endpoint: /accounts/login/
  // Request: { email, password }
  // Response: { user: User, access: token }
  login: async (email, password) => {
    try {
      const response = await api.post('/accounts/login/', { email, password });

      if (response.data.access && response.data.user) {
        localStorage.setItem('token', response.data.access);
        localStorage.setItem('user', JSON.stringify(response.data.user));

        if (response.data.user.name) {
          localStorage.setItem('userName', response.data.user.name);
        }
      }

      return response.data;
    } catch (error) {
      console.error('Login error:', error);

      if (error.response?.data?.non_field_errors) {
        const errorMsg = error.response.data.non_field_errors[0];
        if (errorMsg === 'Invalid email or password.') {
          throw new Error('البريد الإلكتروني أو كلمة المرور غير صحيحة');
        }
      }

      throw new Error(error.response?.data?.message || 'حدث خطأ أثناء تسجيل الدخول');
    }
  },

  // Send password reset code
  // Endpoint: /accounts/forgot-password/
  // Request: { email }
  sendResetCode: async (email) => {
    try {
      const response = await api.post('/accounts/forgot-password/', { email });
      return response.data;
    } catch (error) {
      console.error('Send reset code error:', error);

      if (error.response?.data?.non_field_errors) {
        const errorMsg = error.response.data.non_field_errors[0];
        if (errorMsg === 'No account found with this email.') {
          throw new Error('لا يوجد حساب مرتبط بهذا البريد الإلكتروني');
        }
      }

      throw new Error(error.response?.data?.message || 'حدث خطأ أثناء إرسال رمز التحقق');
    }
  },

  // Verify reset code and set new password
  // Endpoint: /accounts/reset-password/
  // Request: { code, new_password }
  verifyResetCode: async (code, newPassword) => {
    try {
      const response = await api.post('/accounts/reset-password/', {
        code,
        new_password: newPassword,
      });
      return response.data;
    } catch (error) {
      console.error('Verify reset code error:', error);

      if (error.response?.data?.code) {
        const errorMsg = error.response.data.code[0];
        if (errorMsg === 'Invalid or already used verification code.') {
          throw new Error('رمز التحقق غير صالح أو تم استخدامه بالفعل');
        }
      }

      throw new Error(error.response?.data?.message || 'حدث خطأ أثناء إعادة تعيين كلمة المرور');
    }
  },

  // Logout
  logout: () => {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    localStorage.removeItem('userName');
  },

  // Get current user
  getCurrentUser: () => {
    const user = localStorage.getItem('user');
    return user ? JSON.parse(user) : null;
  },

  // Get user name
  getUserName: () => {
    return localStorage.getItem('userName');
  },

  // Check if user is logged in
  isLoggedIn: () => {
    return !!localStorage.getItem('token');
  },

  // Join Us form submission
  // Endpoint: /core/join-request/
  // Request: { full_name, phone, email, city, birthdate, nationality, about_me? }
  // Response: 201 Created on success
  joinUs: async (fullName, phone, email, city, birthdate, nationality, bio = null) => {
    try {
      // Build payload matching Flutter implementation
      const payload = {
        full_name: fullName,
        phone: phone,
        email: email,
        city: city,
        birthdate: birthdate,
        nationality: nationality,
      };

      // Only add bio if provided (matching Flutter's conditional)
      if (bio && bio.trim()) {
        payload.about_me = bio.trim();
      }

      const response = await api.post('/core/join-request/', payload);

      // Check for 201 status (Created) like Flutter does
      if (response.status === 201) {
        console.log('Join request successful:', response.data);
        return response.data;
      }

      throw new Error('فشل إرسال الطلب');
    } catch (error) {
      console.error('Join us error:', error);

      // Handle specific validation errors from backend
      if (error.response?.data) {
        const errorData = error.response.data;

        // Check for field-specific errors
        if (errorData.email) {
          const emailError = Array.isArray(errorData.email)
            ? errorData.email[0]
            : errorData.email;

          if (emailError.includes('already exists') || emailError.includes('unique')) {
            throw new Error('البريد الإلكتروني مستخدم بالفعل');
          }
          throw new Error('البريد الإلكتروني غير صالح');
        }

        if (errorData.phone) {
          const phoneError = Array.isArray(errorData.phone)
            ? errorData.phone[0]
            : errorData.phone;
          throw new Error(`رقم الهاتف غير صالح: ${phoneError}`);
        }

        if (errorData.full_name) {
          throw new Error('الاسم الكامل مطلوب');
        }

        if (errorData.city) {
          throw new Error('المدينة مطلوبة');
        }

        if (errorData.birthdate) {
          throw new Error('تاريخ الميلاد غير صالح');
        }

        if (errorData.nationality) {
          throw new Error('الجنسية مطلوبة');
        }

        // Generic validation error
        if (errorData.detail) {
          throw new Error(errorData.detail);
        }

        // If there are any other field errors
        const firstError = Object.values(errorData)[0];
        if (firstError) {
          const errorMessage = Array.isArray(firstError) ? firstError[0] : firstError;
          throw new Error(errorMessage);
        }
      }

      // Handle network errors
      if (error.code === 'ERR_NETWORK') {
        throw new Error('فشل الاتصال بالخادم. تحقق من اتصال الإنترنت');
      }

      // Generic error
      throw new Error('حدث خطأ أثناء إرسال البيانات. الرجاء المحاولة مرة أخرى');
    }
  },
};