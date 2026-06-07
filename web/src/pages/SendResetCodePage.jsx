import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Mail, ArrowRight, Send, AlertCircle, Loader, CheckCircle } from 'lucide-react';

const SendResetCodePage = () => {
  const navigate = useNavigate();
  const { sendResetCode } = useAuth();
  const [email, setEmail] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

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

  const handleChange = (e) => {
    setEmail(e.target.value);
    if (error) {
      setError('');
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    const validationError = validateEmail(email);
    if (validationError) {
      setError(validationError);
      return;
    }

    setIsLoading(true);

    try {
      await sendResetCode(email);
      // Navigate to verify code screen on success
      navigate('/verify-reset-code', { state: { email } });
    } catch (err) {
      setError(err.message || 'فشل إرسال الرمز');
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

          {/* Reset Password Card */}
          <div className="relative z-10">
            {/* Header */}
            <div className="text-center mb-8">
              <div className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-6">
                <Mail className="w-5 h-5 text-[#A3C1A8]" />
                <span className="text-[#345247] font-cairo font-bold text-sm">استعادة كلمة المرور</span>
              </div>

              <h1 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247] mb-4">
                نسيت كلمة المرور؟
              </h1>
              <p className="text-lg text-[#345247]/70 font-cairo">
                أدخل بريدك الإلكتروني وسنرسل لك رمز التحقق
              </p>
            </div>

            {/* Info Card */}
            <div className="bg-gradient-to-r from-blue-50 to-cyan-50 border border-blue-200 rounded-2xl p-6 mb-8">
              <div className="flex items-start gap-3">
                <div className="p-2 bg-blue-100 rounded-xl flex-shrink-0">
                  <CheckCircle className="text-blue-600 w-5 h-5" />
                </div>
                <div>
                  <h3 className="text-[#345247] font-cairo font-bold text-base mb-2">
                    كيف يعمل؟
                  </h3>
                  <ul className="text-[#345247]/70 font-cairo text-sm space-y-1">
                    <li>• أدخل بريدك الإلكتروني</li>
                    <li>• ستصلك رسالة تحتوي على رمز التحقق</li>
                    <li>• أدخل الرمز وقم بإنشاء كلمة مرور جديدة</li>
                  </ul>
                </div>
              </div>
            </div>

            {/* Form Card */}
            <div className="bg-white rounded-3xl shadow-xl shadow-black/5 p-8 sm:p-10 border border-slate-100">
              <form onSubmit={handleSubmit} className="space-y-6">
                {/* General Error */}
                {error && (
                  <div className="bg-red-50 border border-red-200 rounded-2xl p-4 flex items-start gap-3">
                    <AlertCircle className="text-red-500 w-5 h-5 flex-shrink-0 mt-0.5" />
                    <p className="text-red-700 font-cairo text-sm">{error}</p>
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
                      className={`w-full pr-12 pl-4 py-4 bg-slate-50 border-2 ${error ? 'border-red-300 focus:border-red-500' : 'border-slate-200 focus:border-[#345247]'
                        } rounded-2xl font-cairo text-[#345247] placeholder:text-[#345247]/30 transition-all duration-300 focus:outline-none focus:ring-4 focus:ring-[#345247]/10`}
                      placeholder="example@mail.com"
                      value={email}
                      onChange={handleChange}
                      disabled={isLoading}
                      dir="ltr"
                    />
                  </div>
                  {error && (
                    <p className="text-red-500 font-cairo text-sm flex items-center gap-2">
                      <AlertCircle className="w-4 h-4" />
                      {error}
                    </p>
                  )}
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
                      جاري الإرسال...
                    </span>
                  ) : (
                    <span className="flex items-center justify-center gap-3">
                      إرسال رمز التحقق
                      <Send className="w-5 h-5 group-hover:-translate-x-1 transition-transform" />
                    </span>
                  )}
                </button>

                {/* Back to Login Link */}
                <div className="text-center pt-4">
                  <button
                    type="button"
                    onClick={() => navigate('/login')}
                    className="text-[#345247] hover:text-[#A3C1A8] font-cairo font-semibold text-sm transition-colors duration-300"
                  >
                    العودة إلى تسجيل الدخول
                  </button>
                </div>
              </form>
            </div>

            {/* Help Note */}
            <div className="mt-8 text-center">
              <div className="inline-flex items-start gap-3 bg-slate-50 rounded-2xl px-6 py-4 border border-slate-200">
                <AlertCircle className="text-[#345247]/60 w-5 h-5 flex-shrink-0 mt-0.5" />
                <div className="text-right">
                  <p className="text-[#345247]/60 font-cairo text-sm">
                    <strong className="text-[#345247]">لم تصلك الرسالة؟</strong><br />
                    تحقق من مجلد الرسائل غير المرغوب فيها (Spam)
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>
  );
};

export default SendResetCodePage;