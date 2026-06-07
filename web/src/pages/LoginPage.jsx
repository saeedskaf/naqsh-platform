import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Mail, Lock, Eye, EyeOff, LogIn, ArrowRight, AlertCircle, Loader } from 'lucide-react';

const LoginPage = () => {
  const navigate = useNavigate();
  const { login } = useAuth();
  const [formData, setFormData] = useState({
    email: '',
    password: ''
  });
  const [errors, setErrors] = useState({});
  const [isLoading, setIsLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);

  const validateEmail = (email) => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!email) {
      return 'الرجاء إدخال البريد الإلكتروني';
    }
    if (!emailRegex.test(email)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  };

  const validatePassword = (password) => {
    if (!password) {
      return 'الرجاء إدخال كلمة المرور';
    }
    if (password.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  };

  const validateForm = () => {
    const newErrors = {};
    const emailError = validateEmail(formData.email);
    const passwordError = validatePassword(formData.password);

    if (emailError) newErrors.email = emailError;
    if (passwordError) newErrors.password = passwordError;

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
    // Clear error for this field when user starts typing
    if (errors[name]) {
      setErrors(prev => ({
        ...prev,
        [name]: null
      }));
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!validateForm()) {
      return;
    }

    setIsLoading(true);

    try {
      await login(formData.email, formData.password);
      navigate('/');
    } catch (error) {
      setErrors({ general: error.message || 'فشل تسجيل الدخول' });
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      {/* Header */}
      <header className="fixed top-0 left-0 right-0 z-50 bg-white/80 backdrop-blur-2xl shadow-lg shadow-black/5">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-20">

            {/* Logo */}
            <button
              onClick={() => navigate('/')}
              className="absolute left-1/2 transform -translate-x-1/2 hover:scale-105 transition-all duration-300"
            >
              <img
                src="/icon.png"
                alt="Naqsh Logo"
                className="h-16 sm:h-20 w-auto drop-shadow-lg"
              />
            </button>

            <div className="w-20"></div>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="pt-32 pb-16">
        <div className="max-w-md mx-auto px-4 sm:px-6 lg:px-8">
          {/* Animated Background */}
          <div className="absolute inset-0 overflow-hidden pointer-events-none">
            <div className="absolute top-20 right-10 w-96 h-96 bg-gradient-to-br from-[#A3C1A8]/20 to-transparent rounded-full blur-3xl animate-pulse" />
            <div className="absolute bottom-20 left-10 w-96 h-96 bg-gradient-to-br from-[#C9A97F]/20 to-transparent rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }} />
          </div>

          {/* Login Card */}
          <div className="relative z-10">
            {/* Header */}
            <div className="text-center mb-8">
              <div className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-6">
                <LogIn className="w-5 h-5 text-[#A3C1A8]" />
                <span className="text-[#345247] font-cairo font-bold text-sm">تسجيل الدخول</span>
              </div>

              <h1 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247] mb-4">
                مرحباً بعودتك
              </h1>
              <p className="text-lg text-[#345247]/70 font-cairo">
                الرجاء إدخال بيانات الحساب للمتابعة
              </p>
            </div>

            {/* Form Card */}
            <div className="bg-white rounded-3xl shadow-xl shadow-black/5 p-8 sm:p-10 border border-slate-100">
              <form onSubmit={handleSubmit} className="space-y-6">
                {/* General Error */}
                {errors.general && (
                  <div className="bg-red-50 border border-red-200 rounded-2xl p-4 flex items-start gap-3">
                    <AlertCircle className="text-red-500 w-5 h-5 flex-shrink-0 mt-0.5" />
                    <p className="text-red-700 font-cairo text-sm">{errors.general}</p>
                  </div>
                )}

                {/* Email Field */}
                <div className="space-y-2">
                  <label htmlFor="email" className="block text-[#345247] font-cairo font-bold text-base">
                    البريد الإلكتروني
                  </label>
                  <div className="relative">
                    <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                      <Mail className="text-[#345247]/40 w-5 h-5" />
                    </div>
                    <input
                      type="email"
                      id="email"
                      name="email"
                      className={`w-full pr-12 pl-4 py-4 bg-slate-50 border-2 ${errors.email ? 'border-red-300 focus:border-red-500' : 'border-slate-200 focus:border-[#345247]'
                        } rounded-2xl font-cairo text-[#345247] placeholder:text-[#345247]/30 transition-all duration-300 focus:outline-none focus:ring-4 focus:ring-[#345247]/10`}
                      placeholder="example@mail.com"
                      value={formData.email}
                      onChange={handleChange}
                      disabled={isLoading}
                      dir="ltr"
                    />
                  </div>
                  {errors.email && (
                    <p className="text-red-500 font-cairo text-sm flex items-center gap-2">
                      <AlertCircle className="w-4 h-4" />
                      {errors.email}
                    </p>
                  )}
                </div>

                {/* Password Field */}
                <div className="space-y-2">
                  <label htmlFor="password" className="block text-[#345247] font-cairo font-bold text-base">
                    كلمة المرور
                  </label>
                  <div className="relative">
                    <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                      <Lock className="text-[#345247]/40 w-5 h-5" />
                    </div>
                    <input
                      type={showPassword ? 'text' : 'password'}
                      id="password"
                      name="password"
                      className={`w-full pr-12 pl-12 py-4 bg-slate-50 border-2 ${errors.password ? 'border-red-300 focus:border-red-500' : 'border-slate-200 focus:border-[#345247]'
                        } rounded-2xl font-cairo text-[#345247] placeholder:text-[#345247]/30 transition-all duration-300 focus:outline-none focus:ring-4 focus:ring-[#345247]/10`}
                      placeholder="••••••••"
                      value={formData.password}
                      onChange={handleChange}
                      disabled={isLoading}
                      dir="ltr"
                    />
                    <button
                      type="button"
                      onClick={() => setShowPassword(!showPassword)}
                      className="absolute left-4 top-1/2 -translate-y-1/2 text-[#345247]/40 hover:text-[#345247] transition-colors"
                    >
                      {showPassword ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
                    </button>
                  </div>
                  {errors.password && (
                    <p className="text-red-500 font-cairo text-sm flex items-center gap-2">
                      <AlertCircle className="w-4 h-4" />
                      {errors.password}
                    </p>
                  )}
                </div>

                {/* Forgot Password */}
                <div className="flex justify-end">
                  <button
                    type="button"
                    onClick={() => navigate('/send-reset-code')}
                    className="text-[#345247] hover:text-[#A3C1A8] font-cairo font-semibold text-sm transition-colors duration-300"
                    disabled={isLoading}
                  >
                    نسيت كلمة المرور؟
                  </button>
                </div>

                {/* Submit Button */}
                <button
                  type="submit"
                  disabled={isLoading}
                  className="group relative w-full bg-gradient-to-r from-[#345247] to-[#2d453b] text-white font-cairo font-black py-5 rounded-2xl hover:shadow-2xl hover:scale-105 transition-all duration-300 text-lg overflow-hidden disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100"
                >
                  {isLoading ? (
                    <span className="flex items-center justify-center gap-3">
                      <Loader className="w-5 h-5 animate-spin" />
                      جاري تسجيل الدخول...
                    </span>
                  ) : (
                    <span className="flex items-center justify-center gap-3">
                      تسجيل الدخول
                      <LogIn className="w-5 h-5 group-hover:-translate-x-1 transition-transform" />
                    </span>
                  )}
                </button>
              </form>
            </div>

            {/* Footer Note */}
            <div className="mt-8 text-center">
              <p className="text-[#345247]/60 font-cairo text-sm">
                بتسجيل الدخول، أنت توافق على{' '}
                <a
                  href="/terms"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-[#345247] hover:text-[#A3C1A8] font-bold transition-colors"
                >
                  الشروط والأحكام
                </a>
                {' '}و{' '}
                <a
                  href="/privacy"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-[#345247] hover:text-[#A3C1A8] font-bold transition-colors"
                >
                  سياسة الخصوصية
                </a>
              </p>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
};

export default LoginPage;