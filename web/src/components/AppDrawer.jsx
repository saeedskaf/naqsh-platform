import React, { useState, useEffect } from 'react';
import { X, Plus, Info, Mail, Shield, FileText, LogOut, LogIn, Loader2 } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

const AppDrawer = ({ isOpen, onClose, setIsLoggingOut }) => {
  const navigate = useNavigate();
  const { isAuthenticated, user, logout } = useAuth();
  const [localLoading, setLocalLoading] = useState(false);

  // Prevent body scroll when drawer is open
  useEffect(() => {
    if (isOpen) {
      document.body.style.overflow = 'hidden';
    } else {
      document.body.style.overflow = 'unset';
    }

    return () => {
      document.body.style.overflow = 'unset';
    };
  }, [isOpen]);

  const handleNavigate = (path) => {
    navigate(path);
    onClose();
  };

  const handleLogout = async () => {
    setLocalLoading(true);
    setIsLoggingOut(true);

    try {
      // Delay for smooth UI transition
      await new Promise(resolve => setTimeout(resolve, 800));
      await logout();

      // Close drawer first
      onClose();

      // Small delay before navigation
      setTimeout(() => {
        navigate('/');
      }, 200);
    } catch (error) {
      console.error('Logout error:', error);
    } finally {
      setTimeout(() => {
        setLocalLoading(false);
        setIsLoggingOut(false);
      }, 1000);
    }
  };

  const MenuItem = ({ icon: Icon, label, onClick, isLoading = false, isDanger = false }) => (
    <button
      onClick={onClick}
      disabled={isLoading}
      className={`w-full flex items-center justify-between px-5 py-4 rounded-2xl transition-all group disabled:opacity-50 disabled:cursor-not-allowed ${isDanger
        ? 'hover:bg-red-50 active:bg-red-100'
        : 'hover:bg-[#345247]/5 active:bg-[#345247]/10'
        }`}
    >
      <div className="flex items-center gap-4">
        {isLoading ? (
          <Loader2 className={`w-5 h-5 animate-spin ${isDanger ? 'text-red-600' : 'text-[#345247]'}`} />
        ) : (
          <div className={`p-2 rounded-xl transition-all duration-300 ${isDanger
            ? 'bg-red-50 text-red-600 group-hover:bg-red-100 group-hover:scale-110'
            : 'bg-[#345247]/10 text-[#345247] group-hover:bg-[#A3C1A8]/20 group-hover:scale-110'
            }`}>
            <Icon className="w-5 h-5" />
          </div>
        )}
        <span className={`font-cairo font-bold text-base ${isDanger ? 'text-red-600' : 'text-[#345247]'
          }`}>
          {label}
        </span>
      </div>
      {!isLoading && (
        <ChevronRight className={`w-5 h-5 transition-transform group-hover:-translate-x-1 ${isDanger ? 'text-red-400' : 'text-[#345247]/40'
          }`} />
      )}
    </button>
  );

  const ChevronRight = ({ className }) => (
    <svg className={className} fill="none" stroke="currentColor" viewBox="0 0 24 24">
      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
    </svg>
  );

  return (
    <>
      {/* Backdrop Overlay */}
      {isOpen && (
        <div
          className="fixed inset-0 bg-black/60 backdrop-blur-sm z-40 transition-opacity duration-300 animate-in fade-in"
          onClick={onClose}
          style={{ touchAction: 'none' }}
        />
      )}

      {/* Drawer */}
      <div
        className={`fixed top-0 right-0 h-full w-[85%] max-w-md bg-white z-50 transform transition-all duration-500 ease-out shadow-2xl ${isOpen ? 'translate-x-0' : 'translate-x-full'
          }`}
      >
        <div className="flex flex-col h-full">
          {/* Header */}
          <div className="relative bg-gradient-to-br from-[#345247] via-[#345247]/95 to-[#2d453b] p-6 pb-8">
            {/* Close Button */}
            <button
              onClick={onClose}
              className="absolute top-4 left-4 text-white/90 hover:text-white hover:bg-white/10 p-2.5 rounded-xl transition-all duration-300 focus:outline-none focus:ring-2 focus:ring-white/30 active:scale-95"
              aria-label="إغلاق القائمة"
            >
              <X size={22} strokeWidth={2.5} />
            </button>

            {/* User Info */}
            <div className="flex items-center gap-4 mt-12">
              <div className="relative">
                {isAuthenticated && user?.name ? (
                  <div className="w-16 h-16 bg-gradient-to-br from-[#A3C1A8] to-[#8fb399] rounded-2xl flex items-center justify-center shadow-lg">
                    <span className="text-white font-cairo font-black text-2xl">
                      {user.name.charAt(0)}
                    </span>
                  </div>
                ) : (
                  <div className="w-16 h-16 bg-white rounded-2xl flex items-center justify-center shadow-lg p-2">
                    <img src="/logo.png" alt="شعار نقش" className="w-full h-full object-contain" />
                  </div>
                )}
                {isAuthenticated && (
                  <div className="absolute -bottom-1 -right-1 w-5 h-5 bg-green-500 rounded-full border-2 border-[#345247]" />
                )}
              </div>
              <div className="flex-1">
                <h3 className="text-white font-cairo font-black text-xl mb-1">
                  {isAuthenticated && user?.name ? user.name : 'مرحباً بك'}
                </h3>
                <p className="text-[#A3C1A8] font-cairo text-sm font-semibold">
                  {isAuthenticated ? 'عضو نشط' : 'في نقش الابتكار'}
                </p>
              </div>
            </div>
          </div>

          {/* Menu Items */}
          <div className="flex-1 overflow-y-auto px-4 py-6 space-y-2">
            {isAuthenticated && (
              <>
                <MenuItem
                  icon={Plus}
                  label="إضافة منشور"
                  onClick={() => handleNavigate('/add-post')}
                />
                <div className="h-px bg-gradient-to-r from-transparent via-[#345247]/20 to-transparent my-4" />
              </>
            )}

            <MenuItem
              icon={Info}
              label="عن نقش"
              onClick={() => handleNavigate('/about')}
            />
            <MenuItem
              icon={Mail}
              label="تواصل معنا"
              onClick={() => handleNavigate('/contact')}
            />

            <div className="h-px bg-gradient-to-r from-transparent via-[#345247]/20 to-transparent my-4" />

            <MenuItem
              icon={Shield}
              label="سياسة الخصوصية"
              onClick={() => handleNavigate('/privacy')}
            />
            <MenuItem
              icon={FileText}
              label="الشروط والأحكام"
              onClick={() => handleNavigate('/terms')}
            />

            <div className="h-px bg-gradient-to-r from-transparent via-[#345247]/20 to-transparent my-4" />

            {isAuthenticated ? (
              <MenuItem
                icon={LogOut}
                label={localLoading ? 'جاري تسجيل الخروج...' : 'تسجيل الخروج'}
                onClick={handleLogout}
                isLoading={localLoading}
                isDanger={true}
              />
            ) : (
              <MenuItem
                icon={LogIn}
                label="تسجيل الدخول"
                onClick={() => handleNavigate('/login')}
              />
            )}
          </div>

          {/* Footer */}
          <div className="border-t border-[#345247]/10 p-6 bg-[#345247]/5">
            <div className="flex items-center justify-center gap-2 mb-3">
              <div className="w-8 h-8 opacity-60">
                <img src="/logo.png" alt="شعار نقش" className="w-full h-full object-contain" />
              </div>
              <div className="text-center">
                <p className="text-[#345247] font-cairo font-bold text-sm">
                  نقش الابتكار
                </p>
              </div>
            </div>
            <p className="text-center text-[#345247]/60 text-xs font-cairo">
              © {new Date().getFullYear()} جميع الحقوق محفوظة
            </p>
          </div>
        </div>
      </div>
    </>
  );
};

export default AppDrawer;