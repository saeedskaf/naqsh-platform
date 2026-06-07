export const validators = {
  email: (email) => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!email) return 'البريد الإلكتروني مطلوب';
    if (!emailRegex.test(email)) return 'البريد الإلكتروني غير صحيح';
    return null;
  },

  phone: (phone) => {
    // Saudi phone number validation (05xxxxxxxx or +966xxxxxxxxx)
    const phoneRegex = /^(05\d{8}|(\+?966)?5\d{8})$/;
    if (!phone) return 'رقم الجوال مطلوب';
    if (!phoneRegex.test(phone.replace(/\s/g, ''))) return 'رقم الجوال غير صحيح';
    return null;
  },

  required: (value, fieldName = 'هذا الحقل') => {
    if (!value || value.trim() === '') return `${fieldName} مطلوب`;
    return null;
  },

  minLength: (value, minLength, fieldName = 'هذا الحقل') => {
    if (value && value.length < minLength) {
      return `${fieldName} يجب أن يكون على الأقل ${minLength} أحرف`;
    }
    return null;
  },

  maxLength: (value, maxLength, fieldName = 'هذا الحقل') => {
    if (value && value.length > maxLength) {
      return `${fieldName} يجب أن لا يتجاوز ${maxLength} حرف`;
    }
    return null;
  },
};
