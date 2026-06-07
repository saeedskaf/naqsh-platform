import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import {
  Menu,
  LayoutGrid,
  Sparkles,
  Rocket,
  ArrowRight,
  ChevronRight,
  Users,
  Target,
  Zap,
  LogIn,
  Mail,
  MapPin,
  Loader2,
  Apple,
  MonitorPlay,
  Instagram,
  Facebook,
  Linkedin,
} from 'lucide-react';
import AppDrawer from '../components/AppDrawer';
import AdBanner from '../components/AdBanner';
import { advertisementsService } from '../services/advertisementsService';
import JoinUsModal from '../components/JoinUsModal';
// Import PartnersModal
import PartnersModal from '../components/PartnersModal';

// --- Constants ---
const NAVIGATION_ITEMS = [
  { label: 'الخدمات', href: 'services', type: 'scroll' },
  { label: 'عن نقش', href: '/about', type: 'navigate' },
  { label: 'تواصل معنا', href: '/contact', type: 'navigate' }
];

const SERVICES = [
  {
    title: 'الاعلانات',
    asset: '/adv.jpg',
    type: 'ads',
    description: 'تصفح أحدث الإعلانات والعروض',
    gradient: 'from-purple-500/90 to-purple-700/90'
  },
  {
    title: 'المقالات',
    asset: '/articles.jpg',
    type: 'articles',
    description: 'اقرأ مقالات ملهمة ومفيدة',
    gradient: 'from-blue-500/90 to-blue-700/90'
  },
  {
    title: 'تطوع',
    asset: '/volunteer.jpg',
    type: 'volunteer',
    description: 'كن جزءاً من التغيير الإيجابي',
    gradient: 'from-emerald-500/90 to-emerald-700/90'
  },
  {
    title: 'الفعاليات والأنشطة',
    asset: '/activities.jpg',
    type: 'activities',
    description: 'شارك في فعالياتنا المميزة',
    gradient: 'from-amber-500/90 to-amber-700/90'
  }
];

const BENEFITS = [
  {
    icon: Users,
    title: 'مجتمع متميز',
    description: 'انضم لمجتمع من المبدعين والمبتكرين',
    color: 'from-pink-500 to-rose-500'
  },
  {
    icon: Target,
    title: 'فرص حقيقية',
    description: 'احصل على فرص تطوع وعمل مميزة',
    color: 'from-blue-500 to-cyan-500'
  },
  {
    icon: Zap,
    title: 'تطوير مستمر',
    description: 'ورش عمل ودورات تدريبية مجانية',
    color: 'from-amber-500 to-orange-500'
  }
];

const SOCIAL_LINKS = [
  {
    name: 'X (Twitter)',
    url: 'https://x.com/naqsh_alibtikar?t=4d_5JJT8PDvjwaTcZy3u6w&s=09',
    icon: (props) => (
      <svg viewBox="0 0 24 24" fill="currentColor" {...props}>
        <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
      </svg>
    )
  },
  {
    name: 'Instagram',
    url: 'https://www.instagram.com/naqshalibtikar?igsh=MWc5dmZvbjltZnMybQ%3D%3D',
    icon: Instagram
  },
  {
    name: 'YouTube',
    url: 'https://youtube.com/@naqshalibtikar?si=ORZO7gLZbJG4gEUd',
    icon: (props) => (
      <svg viewBox="0 0 24 24" fill="currentColor" {...props}>
        <path d="M23.498 6.186a3.016 3.016 0 0 0-2.122-2.136C19.505 3.545 12 3.545 12 3.545s-7.505 0-9.377.505A3.017 3.017 0 0 0 .502 6.186C0 8.07 0 12 0 12s0 3.93.502 5.814a3.016 3.016 0 0 0 2.122 2.136c1.871.505 9.376.505 9.376.505s7.505 0 9.377-.505a3.015 3.015 0 0 0 2.122-2.136C24 15.93 24 12 24 12s0-3.93-.502-5.814zM9.545 15.568V8.432L15.818 12l-6.273 3.568z"/>
      </svg>
    )
  },
  {
    name: 'Snapchat',
    url: 'https://snapchat.com/add/naqshalibtikar?share_id=eTehwVJfhs4&locale=ar-SA',
    icon: (props) => (
      <svg viewBox="0 0 24 24" fill="currentColor" {...props}>
        <path d="M12.065 2.004C8.92 2.004 7.005 4.45 7.005 6.8c0 .738-.36 1.947-1.293 1.947-.207 0-.444-.033-.643-.033-.028 0-.242.015-.242.222 0 .485.456.728 1.114.927.088.027.147.046.191.046.061 0 .087.047.087.135 0 .153-.096.423-.29.87-.408.935-1.029 1.77-3.094 2.397-.16.047-.231.134-.231.244 0 .132.086.265.306.353 1.189.474 2.647.92 3.107 2.224.09.259.036.602-.289.95-.191.207-.382.414-.382.718 0 .316.203.557.588.645.09.021.181.032.269.032.382 0 .657-.177.876-.417.266-.294.538-.417.876-.417.245 0 .548.094.926.228.474.169.997.358 1.667.358.67 0 1.193-.19 1.667-.358.378-.134.681-.228.926-.228.338 0 .61.123.876.417.219.24.494.417.876.417.088 0 .179-.011.269-.032.385-.088.588-.329.588-.645 0-.304-.191-.511-.382-.718-.325-.348-.379-.691-.289-.95.46-1.304 1.918-1.75 3.107-2.224.22-.088.306-.221.306-.353 0-.11-.071-.197-.231-.244-2.065-.627-2.686-1.462-3.094-2.397-.194-.447-.29-.717-.29-.87 0-.088.026-.135.087-.135.044 0 .103-.019.191-.046.658-.199 1.114-.442 1.114-.927 0-.207-.214-.222-.242-.222-.199 0-.436.033-.643.033-.933 0-1.293-1.209-1.293-1.947 0-2.35-1.915-4.796-5.06-4.796h-.13z" />
      </svg>
    )
  },
  {
    name: 'Telegram',
    url: 'https://t.me/+966595755938',
    icon: (props) => (
      <svg viewBox="0 0 24 24" fill="currentColor" {...props}>
        <path d="M11.944 0A12 12 0 0 0 0 12a12 12 0 0 0 12 12 12 12 0 0 0 12-12A12 12 0 0 0 12 0a12 12 0 0 0-.056 0zm4.962 7.224c.1-.002.321.023.465.14a.506.506 0 0 1 .171.325c.016.093.036.306.02.472-.18 1.898-.962 6.502-1.36 8.627-.168.9-.499 1.201-.82 1.23-.696.065-1.225-.46-1.9-.902-1.056-.693-1.653-1.124-2.678-1.8-1.185-.78-.417-1.21.258-1.91.177-.184 3.247-2.977 3.307-3.23.007-.032.014-.15-.056-.212s-.174-.041-.249-.024c-.106.024-1.793 1.14-5.061 3.345-.48.33-.913.49-1.302.48-.428-.008-1.252-.241-1.865-.44-.752-.245-1.349-.374-1.297-.789.027-.216.325-.437.893-.663 3.498-1.524 5.83-2.529 6.998-3.014 3.332-1.386 4.025-1.627 4.476-1.635z" />
      </svg>
    )
  },
  {
    name: 'Facebook',
    url: 'https://www.facebook.com/profile.php?id=61578860236949',
    icon: Facebook
  },
  {
    name: 'LinkedIn',
    url: 'https://www.linkedin.com/company/%D9%86%D9%82%D8%B4-%D8%A7%D9%84%D8%A5%D8%A8%D8%AA%D9%83%D8%A7%D8%B1/',
    icon: Linkedin
  },
  {
    name: 'TikTok',
    url: 'https://www.tiktok.com/@naqshalibtikar',
    icon: (props) => (
      <svg viewBox="0 0 24 24" fill="currentColor" {...props}>
        <path d="M19.59 6.69a4.83 4.83 0 01-3.77-4.25V2h-3.45v13.67a2.89 2.89 0 01-5.2 1.74 2.89 2.89 0 012.31-4.64 2.93 2.93 0 01.88.13V9.4a6.84 6.84 0 00-1-.05A6.33 6.33 0 005 20.1a6.34 6.34 0 0010.86-4.43v-7a8.16 8.16 0 004.77 1.52v-3.4a4.85 4.85 0 01-1-.1z" />
      </svg>
    )
  }
];

// --- Official WhatsApp SVG Icon ---
const WhatsAppIcon = ({ className = 'w-5 h-5', ...props }) => (
  <svg
    viewBox="0 0 24 24"
    fill="currentColor"
    className={className}
    {...props}
  >
    <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z" />
  </svg>
);

const HomePage = () => {
  const navigate = useNavigate();
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [advertisements, setAdvertisements] = useState([]);
  const [isLoggingOut, setIsLoggingOut] = useState(false);
  const [showJoinModal, setShowJoinModal] = useState(false);
  // State to control PartnersModal visibility
  const [showPartnersModal, setShowPartnersModal] = useState(false);

  useEffect(() => {
    fetchAdvertisements();
  }, []);

  const fetchAdvertisements = async () => {
    try {
      const data = await advertisementsService.getAdvertisements();
      setAdvertisements(Array.isArray(data) ? data : []);
    } catch (error) {
      console.error('Failed to load advertisements:', error);
      setAdvertisements([]);
    }
  };

  const handleLogoClick = () => {
    navigate('/');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleNavItemClick = (item) => {
    if (item.type === 'navigate') {
      navigate(item.href);
    } else {
      scrollToSection(item.href);
    }
  };

  const scrollToSection = (sectionId) => {
    const element = document.getElementById(sectionId);
    if (element) {
      element.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  };

  // Handler to open PartnersModal
  const handlePartnersClick = () => {
    setShowPartnersModal(true);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      {/* Global Logout Overlay */}
      {isLoggingOut && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-md z-[100] flex items-center justify-center">
          <div className="bg-white rounded-3xl p-10 shadow-2xl flex flex-col items-center gap-6 animate-in fade-in zoom-in-95 duration-300">
            <div className="relative">
              <Loader2 className="w-16 h-16 text-[#345247] animate-spin" />
              <div className="absolute inset-0 w-16 h-16 border-4 border-[#A3C1A8]/30 rounded-full animate-ping" />
            </div>
            <div className="text-center">
              <p className="text-[#345247] font-cairo font-bold text-xl mb-2">جاري تسجيل الخروج</p>
              <p className="text-[#345247]/60 font-cairo text-sm">الرجاء الانتظار...</p>
            </div>
          </div>
        </div>
      )}

      {/* Header Component */}
      <Header
        onMenuClick={() => setDrawerOpen(true)}
        onLogoClick={handleLogoClick}
        onLoginClick={() => navigate('/login')}
        onNavItemClick={handleNavItemClick}
        setIsLoggingOut={setIsLoggingOut}
      />

      {/* Drawer Component */}
      <AppDrawer
        isOpen={drawerOpen}
        onClose={() => setDrawerOpen(false)}
        setIsLoggingOut={setIsLoggingOut}
      />

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-32">
        <HeroSection onJoinClick={() => setShowJoinModal(true)} />

        {/* Advertisements Banner Section */}
        {advertisements.length > 0 && (
          <section className="mb-20">
            <div className="relative bg-white rounded-3xl shadow-xl shadow-black/5 p-8 border border-slate-100 overflow-hidden">
              <div className="absolute top-0 right-0 w-64 h-64 bg-gradient-to-br from-[#A3C1A8]/10 to-transparent rounded-full blur-3xl" />
              <AdBanner items={advertisements} height={90} />
            </div>
          </section>
        )}

        <ServicesSection onServiceClick={(type) => navigate(`/posts/${type}`)} />
        <BenefitsMobileSection />
        <CTASection onJoinClick={() => setShowJoinModal(true)} />
      </main>

      {/* Footer Component, passing handler for PartnersModal */}
      <Footer navigate={navigate} onPartnersClick={handlePartnersClick} />

      {/* Modals */}
      <JoinUsModal
        isOpen={showJoinModal}
        onClose={() => setShowJoinModal(false)}
      />
      {/* Partners Modal */}
      <PartnersModal
        isOpen={showPartnersModal}
        onClose={() => setShowPartnersModal(false)}
      />
    </div>
  );
};

// --- Header Component ---
const Header = ({ onMenuClick, onLogoClick, onLoginClick, onNavItemClick, setIsLoggingOut }) => {
  const { user, isAuthenticated, logout } = useAuth();
  const navigate = useNavigate();

  const handleLogout = async () => {
    setIsLoggingOut(true);
    try {
      await new Promise(resolve => setTimeout(resolve, 800));
      await logout();
      navigate('/');
    } catch (error) {
      console.error('Logout error:', error);
    } finally {
      setIsLoggingOut(false);
    }
  };

  return (
    <header
      className="
                fixed top-0 left-0 right-0 z-50
                transition-all duration-500
                bg-white/80
                backdrop-blur-2xl shadow-lg shadow-black/5
            "
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-20">
          <button
            onClick={onMenuClick}
            className="lg:hidden p-2.5 rounded-2xl transition-all duration-300 active:scale-95 text-gray-800 hover:bg-black/5"
            aria-label="Open menu"
          >
            <Menu size={24} strokeWidth={2.5} />
          </button>

          <nav className="hidden lg:flex items-center gap-1">
            {NAVIGATION_ITEMS.map((item) => (
              <button
                key={item.href}
                onClick={() => onNavItemClick(item)}
                className="relative px-5 py-2.5 font-cairo font-bold text-sm group transition-all duration-300 text-gray-800 hover:text-gray-900"
              >
                <span className="relative z-10">{item.label}</span>
                <span className="absolute inset-0 bg-black/5 rounded-2xl scale-0 group-hover:scale-100 transition-transform duration-300" />
              </button>
            ))}
          </nav>

          <button
            onClick={onLogoClick}
            className="absolute left-1/2 transform -translate-x-1/2 hover:scale-105 transition-all duration-300 active:scale-95"
            aria-label="Go to home"
          >
            <img
              src="/icon.png"
              alt="Naqsh Logo"
              className="h-16 sm:h-20 w-auto drop-shadow-lg"
            />
          </button>

          <div className="hidden lg:flex items-center gap-3">
            {isAuthenticated ? (
              <>
                <button
                  onClick={() => navigate('/add-post')}
                  className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247] to-[#2d453b] text-white hover:shadow-lg font-cairo font-bold px-5 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                >
                  <LayoutGrid size={18} />
                  <span>إضافة منشور</span>
                </button>

                <div className="inline-flex items-center gap-2 bg-black/5 px-4 py-2.5 rounded-xl text-gray-800">
                  <div className="w-8 h-8 bg-gradient-to-br from-[#345247] to-[#A3C1A8] rounded-full flex items-center justify-center">
                    <span className="text-white font-cairo font-bold text-sm">
                      {user?.name?.charAt(0) || 'U'}
                    </span>
                  </div>
                  <span className="font-cairo font-bold text-sm">
                    {user?.name || 'مستخدم'}
                  </span>
                </div>

                <button
                  onClick={handleLogout}
                  className="inline-flex items-center gap-2 text-gray-800 hover:bg-red-100 hover:text-red-700 font-cairo font-semibold px-5 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
                >
                  <LogIn size={18} />
                  <span>تسجيل الخروج</span>
                </button>
              </>
            ) : (
              <button
                onClick={onLoginClick}
                className="inline-flex items-center gap-2 text-gray-800 hover:bg-black/5 font-cairo font-semibold px-5 py-2.5 rounded-xl transition-all duration-300 hover:scale-105 active:scale-95"
              >
                <LogIn size={18} />
                <span>تسجيل الدخول</span>
              </button>
            )}
          </div>

          <div className="lg:hidden w-10" />
        </div>
      </div>
    </header>
  );
};


// --- Hero Section Component ---
const HeroSection = ({ onJoinClick }) => (
  <section className="py-12 sm:py-20 relative">
    <div className="absolute inset-0 overflow-hidden pointer-events-none">
      <div className="absolute top-20 right-10 w-72 h-72 bg-gradient-to-br from-[#A3C1A8]/20 to-transparent rounded-full blur-3xl animate-pulse" />
      <div className="absolute bottom-20 left-10 w-96 h-96 bg-gradient-to-br from-[#C9A97F]/20 to-transparent rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }} />
    </div>

    <div className="grid lg:grid-cols-2 gap-12 items-center relative z-10">
      <div className="text-center lg:text-right space-y-8">
        <div className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm text-[#345247] font-cairo font-bold px-6 py-3 rounded-full border border-[#345247]/20 shadow-lg shadow-[#345247]/5">
          <Sparkles size={20} className="text-[#A3C1A8]" />
          <span>مرحباً بك في نقش الابتكار</span>
        </div>

        <div className="space-y-4">
          <h1 className="text-5xl sm:text-6xl lg:text-7xl font-cairo font-black text-[#345247] leading-tight">
            معك نبدأ رحلة
            <span className="block mt-2 text-[#A3C1A8]">
              الإبداع والتأثير
            </span>
          </h1>
        </div>

        <p className="text-xl text-[#345247]/70 font-cairo leading-relaxed max-w-2xl mx-auto lg:mx-0">
          انضم إلى مجتمعنا المتنامي من المبدعين والمبتكرين. معاً نصنع الفرق ونحقق التغيير الإيجابي في مجتمعنا
        </p>

        <div className="flex flex-col sm:flex-row gap-4 justify-center lg:justify-start">
          <button
            onClick={onJoinClick}
            className="group inline-flex items-center justify-center gap-3 bg-gradient-to-r from-[#345247] to-[#345247]/90 text-white font-cairo font-bold px-8 py-5 rounded-2xl hover:shadow-2xl hover:scale-105 transition-all duration-300 active:scale-100"
          >
            <span>انضم إلينا الآن</span>
            <ArrowRight className="w-5 h-5 group-hover:-translate-x-1 transition-transform" />
          </button>

          <button
            onClick={() => {
              const element = document.getElementById('services');
              if (element) element.scrollIntoView({ behavior: 'smooth' });
            }}
            className="inline-flex items-center justify-center gap-3 bg-white text-[#345247] font-cairo font-bold px-8 py-5 rounded-2xl border-2 border-[#345247]/20 hover:border-[#345247] hover:shadow-xl transition-all duration-300 active:scale-95"
          >
            <span>اكتشف المزيد</span>
            <ChevronRight className="w-5 h-5" />
          </button>
        </div>
      </div>

      <div className="hidden lg:block">
        <div className="space-y-4">
          {BENEFITS.map((benefit, index) => (
            <div
              key={index}
              className="group relative bg-white rounded-3xl p-8 shadow-xl shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-500 hover:scale-105 border border-slate-100"
              style={{ animationDelay: `${index * 150}ms` }}
            >
              <div className="flex items-start gap-5">
                <div className={`p-4 bg-gradient-to-br ${benefit.color} rounded-2xl shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300`}>
                  <benefit.icon className="w-7 h-7 text-white" />
                </div>
                <div className="flex-1">
                  <h4 className="text-[#345247] font-cairo font-black text-xl mb-2">
                    {benefit.title}
                  </h4>
                  <p className="text-[#345247]/60 font-cairo text-base leading-relaxed">
                    {benefit.description}
                  </p>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  </section>
);

// --- Services Section Component ---
const ServicesSection = ({ onServiceClick }) => (
  <section id="services" className="py-20">
    <div className="text-center mb-16 space-y-4">
      <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm text-[#345247] font-cairo font-bold px-6 py-3 rounded-full border border-[#345247]/20 shadow-lg">
        <LayoutGrid size={22} />
        <span>خدماتنا</span>
      </div>
      <h2 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247]">
        خدمات نقش الابتكار
      </h2>
      <p className="text-xl text-[#345247]/60 font-cairo max-w-3xl mx-auto leading-relaxed">
        استكشف مجموعة متنوعة من الخدمات المصممة لدعم رحلتك نحو الإبداع والتميز
      </p>
    </div>

    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
      {SERVICES.map((service) => (
        <button
          key={service.type}
          onClick={() => onServiceClick(service.type)}
          className="group relative rounded-3xl overflow-hidden bg-white shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-500 hover:scale-105 active:scale-100"
        >
          <div className="relative h-80 overflow-hidden">
            <img
              src={service.asset}
              alt={service.title}
              className="w-full h-full object-cover transition-transform duration-700 group-hover:scale-110"
            />

            <div className={`absolute inset-0 bg-gradient-to-t ${service.gradient} opacity-60 group-hover:opacity-80 transition-opacity duration-300`} />

            <div className="absolute inset-0 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -skew-x-12 transform translate-x-[-200%] group-hover:translate-x-[200%] transition-transform duration-1000" />
            </div>
          </div>

          <div className="absolute bottom-0 left-0 right-0 p-6 bg-gradient-to-t from-black/80 to-transparent">
            <div className="space-y-3">
              <h3 className="text-white font-cairo font-black text-2xl">
                {service.title}
              </h3>
              <p className="text-white/90 font-cairo text-base leading-relaxed">
                {service.description}
              </p>

              <div className="flex items-center gap-2 text-white font-cairo font-bold text-base pt-2">
                <span>استكشف الآن</span>
                <ChevronRight className="w-5 h-5 group-hover:-translate-x-2 transition-transform duration-300" />
              </div>
            </div>
          </div>
        </button>
      ))}
    </div>
  </section>
);

// --- Benefits Mobile Section Component ---
const BenefitsMobileSection = () => (
  <section className="lg:hidden py-16">
    <div className="space-y-5">
      {BENEFITS.map((benefit, index) => (
        <div
          key={index}
          className="group relative bg-white rounded-3xl p-6 shadow-lg shadow-black/5 hover:shadow-xl transition-all duration-300 border border-slate-100"
        >
          <div className="flex items-start gap-5">
            <div className={`p-4 bg-gradient-to-br ${benefit.color} rounded-2xl shadow-lg group-hover:scale-110 transition-transform duration-300`}>
              <benefit.icon className="w-6 h-6 text-white" />
            </div>
            <div className="flex-1">
              <h4 className="text-[#345247] font-cairo font-black text-xl mb-2">
                {benefit.title}
              </h4>
              <p className="text-[#345247]/60 font-cairo leading-relaxed">
                {benefit.description}
              </p>
            </div>
          </div>
        </div>
      ))}
    </div>
  </section>
);

// --- CTA Section Component ---
const CTASection = ({ onJoinClick }) => (
  <section className="py-20 mb-20">
    <div className="relative overflow-hidden bg-gradient-to-br from-[#345247] via-[#345247]/95 to-[#2d453b] rounded-3xl shadow-2xl">
      <div className="absolute inset-0 opacity-20">
        <div className="absolute top-0 right-0 w-96 h-96 bg-gradient-to-br from-white to-transparent rounded-full -translate-y-1/2 translate-x-1/2 animate-pulse" />
        <div className="absolute bottom-0 left-0 w-80 h-80 bg-gradient-to-br from-[#A3C1A8] to-transparent rounded-full translate-y-1/2 -translate-x-1/2 animate-pulse" style={{ animationDelay: '1s' }} />
      </div>

      <div className="relative z-10 px-6 py-20 sm:px-12 text-center">
        <div className="inline-flex items-center gap-3 bg-white/20 backdrop-blur-md px-6 py-3 rounded-full mb-8 shadow-lg">
          <Rocket className="w-6 h-6 text-white" />
          <span className="text-white font-cairo font-bold">ابدأ رحلتك الآن</span>
        </div>

        <h3 className="text-4xl sm:text-5xl lg:text-6xl font-cairo font-black text-white mb-6 leading-tight">
          هل أنت مستعد للانضمام؟
        </h3>

        <p className="text-xl sm:text-2xl text-white/90 font-cairo mb-12 max-w-3xl mx-auto leading-relaxed">
          انضم إلى مجتمع نقش الابتكار اليوم وابدأ رحلتك نحو الإبداع والتأثير الإيجابي
        </p>

        <button
          onClick={onJoinClick}
          className="group relative inline-flex items-center gap-4 bg-white text-[#345247] font-cairo font-black px-12 py-6 rounded-2xl hover:shadow-2xl hover:scale-105 transition-all duration-300 text-xl overflow-hidden active:scale-100"
        >
          <span className="absolute inset-0 bg-gradient-to-r from-[#A3C1A8] to-white opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
          <span className="relative z-10">انضم إلينا الآن</span>
          <ArrowRight className="w-7 h-7 relative z-10 group-hover:-translate-x-1 transition-transform" />
        </button>
      </div>
    </div>
  </section>
);


const Footer = ({ navigate, onPartnersClick }) => (
  <footer className="bg-gradient-to-b from-gray-900 via-black to-gray-950 text-white relative overflow-hidden">
    {/* Enhanced Decorative Elements */}
    <div className="absolute inset-0 opacity-10">
      <div className="absolute top-0 right-0 w-[600px] h-[600px] bg-[#A3C1A8] rounded-full blur-[120px] animate-pulse"></div>
      <div className="absolute bottom-0 left-0 w-[500px] h-[500px] bg-[#8FB098] rounded-full blur-[100px] animate-pulse" style={{ animationDelay: '1s' }}></div>
    </div>

    {/* Subtle Grid Pattern Overlay */}
    <div className="absolute inset-0 opacity-[0.02]" style={{
      backgroundImage: `linear-gradient(#A3C1A8 1px, transparent 1px), linear-gradient(90deg, #A3C1A8 1px, transparent 1px)`,
      backgroundSize: '50px 50px'
    }}></div>

    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 relative z-10">
      {/* Main Content Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-8 lg:gap-12 mb-12">
        {/* Column 1: Brand & Description */}
        <div className="lg:col-span-1">
          <div className="mb-6 group">
            <img 
              src="/logo.png" 
              alt="Naqsh Logo" 
              className="h-16 mb-4 brightness-110 transition-all duration-300 group-hover:brightness-125 group-hover:scale-105" 
            />
          </div>
          <p className="text-gray-400 font-cairo leading-relaxed text-sm mb-6 hover:text-gray-300 transition-colors duration-300">
            نقش الابتكار - منصة تجمع المبدعين والمبتكرين لصنع التغيير الإيجابي في المجتمع من خلال الإبداع والتعاون
          </p>
          {/* Social Links - Mobile/Tablet */}
          <div className="flex items-center gap-3 lg:hidden">
            {SOCIAL_LINKS.map((social) => {
              const Icon = social.icon;
              return (
                <a
                  key={social.name}
                  href={social.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="w-10 h-10 flex items-center justify-center rounded-lg bg-gray-800/50 backdrop-blur-sm text-gray-400 hover:bg-[#A3C1A8] hover:text-white transition-all duration-300 hover:scale-110 hover:rotate-6 border border-gray-700/50 hover:border-[#A3C1A8]"
                  aria-label={social.name}
                >
                  <Icon className="w-4 h-4" />
                </a>
              );
            })}
          </div>
        </div>

        {/* Column 2: Quick Links */}
        <div>
          <h4 className="text-white font-cairo font-bold text-lg mb-6 relative inline-block group">
            روابط سريعة
            <span className="absolute bottom-0 right-0 w-12 h-0.5 bg-gradient-to-l from-[#A3C1A8] to-[#8FB098] transition-all duration-300 group-hover:w-full"></span>
          </h4>
          <ul className="space-y-3.5">
            {[
              { label: 'عن نقش', action: () => navigate('/about') },
              { label: 'تواصل معنا', action: () => navigate('/contact') },
              { label: 'سياسة الخصوصية', action: () => navigate('/privacy') },
              { label: 'الشروط والأحكام', action: () => navigate('/terms') },
            ].map((link, index) => (
              <li key={index}>
                <button
                  onClick={link.action}
                  className="text-gray-400 hover:text-[#A3C1A8] font-cairo transition-all duration-300 hover:translate-x-[-6px] inline-flex items-center gap-2 group/link"
                >
                  <span className="w-0 h-px bg-[#A3C1A8] transition-all duration-300 group-hover/link:w-3"></span>
                  {link.label}
                </button>
              </li>
            ))}
          </ul>
        </div>

        {/* Column 2.5: Partners */}
        <div>
          <h4 className="text-white font-cairo font-bold text-lg mb-6 relative inline-block group">
            شركاؤنا
            <span className="absolute bottom-0 right-0 w-12 h-0.5 bg-gradient-to-l from-[#A3C1A8] to-[#8FB098] transition-all duration-300 group-hover:w-full"></span>
          </h4>
          <button
            onClick={onPartnersClick}
            className="text-gray-400 hover:text-[#A3C1A8] font-cairo transition-all duration-300 hover:translate-x-[-6px] inline-flex items-center gap-2 group/link"
          >
            <span className="w-0 h-px bg-[#A3C1A8] transition-all duration-300 group-hover/link:w-3"></span>
            عرض الشركاء
          </button>
        </div>

        {/* Column 3: Contact Info */}
        <div>
          <h4 className="text-white font-cairo font-bold text-lg mb-6 relative inline-block group">
            تواصل معنا
            <span className="absolute bottom-0 right-0 w-12 h-0.5 bg-gradient-to-l from-[#A3C1A8] to-[#8FB098] transition-all duration-300 group-hover:w-full"></span>
          </h4>
          <ul className="space-y-5">
            <li className="flex items-start gap-3 group/item">
              <div className="w-11 h-11 rounded-xl bg-gradient-to-br from-gray-800 to-gray-900 flex items-center justify-center flex-shrink-0 group-hover/item:from-[#A3C1A8] group-hover/item:to-[#8FB098] transition-all duration-300 shadow-lg group-hover/item:shadow-[#A3C1A8]/20 border border-gray-700/50 group-hover/item:border-[#A3C1A8]">
                <Mail className="w-5 h-5 text-[#A3C1A8] group-hover/item:text-white transition-colors" />
              </div>
              <div className="flex-1">
                <p className="text-gray-500 font-cairo text-xs mb-1.5">البريد الإلكتروني</p>
                <a
                  href="mailto:support@naqshalibtikar.com"
                  className="text-gray-300 hover:text-[#A3C1A8] font-cairo text-sm transition-colors break-all leading-relaxed"
                >
                  support@naqshalibtikar.com
                </a>
              </div>
            </li>

            <li className="flex items-start gap-3 group/item">
              <div className="w-11 h-11 rounded-xl bg-gradient-to-br from-gray-800 to-gray-900 flex items-center justify-center flex-shrink-0 group-hover/item:from-[#A3C1A8] group-hover/item:to-[#8FB098] transition-all duration-300 shadow-lg group-hover/item:shadow-[#A3C1A8]/20 border border-gray-700/50 group-hover/item:border-[#A3C1A8]">
                <WhatsAppIcon className="w-5 h-5 text-[#A3C1A8] group-hover/item:text-white transition-colors" />
              </div>
              <div className="flex-1">
                <p className="text-gray-500 font-cairo text-xs mb-1.5">واتساب</p>
                <a
                  href="https://wa.me/966569658212"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-gray-300 hover:text-[#A3C1A8] font-cairo text-sm transition-colors"
                >
                  966569658212+
                </a>
              </div>
            </li>

            <li className="flex items-start gap-3 group/item">
              <div className="w-11 h-11 rounded-xl bg-gradient-to-br from-gray-800 to-gray-900 flex items-center justify-center flex-shrink-0 group-hover/item:from-[#A3C1A8] group-hover/item:to-[#8FB098] transition-all duration-300 shadow-lg group-hover/item:shadow-[#A3C1A8]/20 border border-gray-700/50 group-hover/item:border-[#A3C1A8]">
                <MapPin className="w-5 h-5 text-[#A3C1A8] group-hover/item:text-white transition-colors" />
              </div>
              <div className="flex-1">
                <p className="text-gray-500 font-cairo text-xs mb-1.5">العنوان</p>
                <p className="text-gray-300 font-cairo text-sm leading-relaxed">المنطقة الشرقية، المملكة العربية السعودية</p>
              </div>
            </li>
          </ul>
        </div>

        {/* Column 4: Download Apps */}
        <div>
          <h4 className="text-white font-cairo font-bold text-lg mb-6 relative inline-block group">
            حمّل التطبيق
            <span className="absolute bottom-0 right-0 w-12 h-0.5 bg-gradient-to-l from-[#A3C1A8] to-[#8FB098] transition-all duration-300 group-hover:w-full"></span>
          </h4>
          <div className="space-y-3.5">
            {/* App Store */}
            <a
              href="https://apps.apple.com/gb/app/%D9%86%D9%82%D8%B4-%D8%A7%D9%84%D8%A7%D8%A8%D8%AA%D9%83%D8%A7%D8%B1/id6755333950"
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-3 px-4 py-3.5 rounded-xl bg-white text-gray-900 hover:bg-gray-50 transition-all duration-300 shadow-lg hover:shadow-2xl hover:shadow-gray-900/20 hover:scale-[1.02] group/app border border-gray-200"
            >
              <div className="w-9 h-9 flex items-center justify-center bg-gray-900 rounded-xl group-hover/app:bg-gray-800 transition-all duration-300 group-hover/app:scale-110">
                <Apple className="w-5 h-5 text-white" />
              </div>
              <div className="flex flex-col items-start leading-tight">
                <span className="text-[10px] uppercase text-gray-600 font-medium">Download on the</span>
                <span className="text-sm font-bold">App Store</span>
              </div>
            </a>

            {/* Google Play */}
            <a
              href="https://play.google.com/store/apps/details?id=com.naqsh.naqsh"
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-3 px-4 py-3.5 rounded-xl bg-gradient-to-br from-gray-800 to-gray-900 border border-gray-700/50 text-white hover:from-gray-750 hover:to-gray-800 hover:border-[#A3C1A8] transition-all duration-300 shadow-lg hover:shadow-2xl hover:shadow-[#A3C1A8]/10 hover:scale-[1.02] group/app"
            >
              <div className="w-9 h-9 flex items-center justify-center bg-gray-700/50 rounded-xl group-hover/app:bg-[#A3C1A8] transition-all duration-300 group-hover/app:scale-110 backdrop-blur-sm">
                <MonitorPlay className="w-5 h-5" />
              </div>
              <div className="flex flex-col items-start leading-tight">
                <span className="text-[10px] uppercase text-gray-400 font-medium">Get it on</span>
                <span className="text-sm font-bold">Google Play</span>
              </div>
            </a>
          </div>

          {/* Social Links - Desktop */}
          <div className="hidden lg:flex items-center gap-3 mt-8">
            {SOCIAL_LINKS.map((social) => {
              const Icon = social.icon;
              return (
                <a
                  key={social.name}
                  href={social.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="w-10 h-10 flex items-center justify-center rounded-lg bg-gray-800/50 backdrop-blur-sm text-gray-400 hover:bg-[#A3C1A8] hover:text-white transition-all duration-300 hover:scale-110 hover:rotate-6 border border-gray-700/50 hover:border-[#A3C1A8] shadow-lg hover:shadow-[#A3C1A8]/20"
                  aria-label={social.name}
                >
                  <Icon className="w-4 h-4" />
                </a>
              );
            })}
          </div>
        </div>
      </div>

      {/* Enhanced Divider */}
      <div className="relative h-px mb-8">
        <div className="absolute inset-0 bg-gradient-to-r from-transparent via-gray-700 to-transparent"></div>
        <div className="absolute inset-0 bg-gradient-to-r from-transparent via-[#A3C1A8]/20 to-transparent blur-sm"></div>
      </div>

      {/* Bottom Section */}
      <div className="flex flex-col md:flex-row items-center justify-between gap-6 text-sm">
        <p className="text-gray-500 font-cairo text-center md:text-right order-2 md:order-1 hover:text-gray-400 transition-colors">
          © 2025 نقش الابتكار. جميع الحقوق محفوظة
        </p>

        <div className="flex flex-wrap items-center justify-center gap-4 text-gray-500 font-cairo order-1 md:order-2">
          <div className="flex items-center gap-2 group">
            <span className="text-xs">الترخيص الإعلامي:</span>
            <span className="px-4 py-1.5 bg-gradient-to-r from-gray-800 to-gray-900 rounded-full text-[#A3C1A8] font-bold text-xs border border-gray-700/50 group-hover:border-[#A3C1A8] transition-all duration-300 group-hover:shadow-lg group-hover:shadow-[#A3C1A8]/20">161382</span>
          </div>
          <div className="flex items-center gap-2 group">
            <span className="text-xs">السجل التجاري:</span>
            <span className="px-4 py-1.5 bg-gradient-to-r from-gray-800 to-gray-900 rounded-full text-[#A3C1A8] font-bold text-xs border border-gray-700/50 group-hover:border-[#A3C1A8] transition-all duration-300 group-hover:shadow-lg group-hover:shadow-[#A3C1A8]/20">7050922405</span>
          </div>
        </div>
      </div>
    </div>
  </footer>
);


export default HomePage;