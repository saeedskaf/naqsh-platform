import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Mail,
  Phone,
  Send,
  Camera,
  Facebook,
  Twitter,
  Music,
  Briefcase,
  Heart,
  MessageCircle,
  Sparkles,
  MapPin,
  Menu,
  X,
  Wheat
} from 'lucide-react';
import AppDrawer from '../components/AppDrawer';

const ContactUsPage = () => {
  const navigate = useNavigate();
  const [isDrawerOpen, setIsDrawerOpen] = useState(false);

  const handleLaunch = (url) => {
    window.open(url, '_blank', 'noopener,noreferrer');
  };

  // --- Custom Social Media Icons (Official-ish Shapes) ---
  const WhatsAppIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z" />
    </svg>
  );

  const XIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
    </svg>
  );

  const SnapchatIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M12.065 2.004C8.92 2.004 7.005 4.45 7.005 6.8c0 .738-.36 1.947-1.293 1.947-.207 0-.444-.033-.643-.033-.028 0-.242.015-.242.222 0 .485.456.728 1.114.927.088.027.147.046.191.046.061 0 .087.047.087.135 0 .153-.096.423-.29.87-.408.935-1.029 1.77-3.094 2.397-.16.047-.231.134-.231.244 0 .132.086.265.306.353 1.189.474 2.647.92 3.107 2.224.09.259.036.602-.289.95-.191.207-.382.414-.382.718 0 .316.203.557.588.645.09.021.181.032.269.032.382 0 .657-.177.876-.417.266-.294.538-.417.876-.417.245 0 .548.094.926.228.474.169.997.358 1.667.358.67 0 1.193-.19 1.667-.358.378-.134.681-.228.926-.228.338 0 .61.123.876.417.219.24.494.417.876.417.088 0 .179-.011.269-.032.385-.088.588-.329.588-.645 0-.304-.191-.511-.382-.718-.325-.348-.379-.691-.289-.95.46-1.304 1.918-1.75 3.107-2.224.22-.088.306-.221.306-.353 0-.11-.071-.197-.231-.244-2.065-.627-2.686-1.462-3.094-2.397-.194-.447-.29-.717-.29-.87 0-.088.026-.135.087-.135.044 0 .103-.019.191-.046.658-.199 1.114-.442 1.114-.927 0-.207-.214-.222-.242-.222-.199 0-.436.033-.643.033-.933 0-1.293-1.209-1.293-1.947 0-2.35-1.915-4.796-5.06-4.796h-.13z" />
    </svg>
  );

  const InstagramIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z" />
    </svg>
  );

  const TikTokIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M19.59 6.69a4.83 4.83 0 0 1-3.77-4.25V2h-3.45v13.67a2.89 2.89 0 0 1-5.2 1.74 2.89 2.89 0 0 1 2.31-4.64 2.93 2.93 0 0 1 .88.13V9.4a6.84 6.84 0 0 0-1-.05A6.33 6.33 0 0 0 5 20.1a6.34 6.34 0 0 0 10.86-4.43v-7a8.16 8.16 0 0 0 4.77 1.52v-3.4a4.85 4.85 0 0 1-1-.1z" />
    </svg>
  );

  const YouTubeIcon = ({ size = 28, style }) => (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="currentColor"
      style={style}
    >
      <path d="M23.498 6.186a3.016 3.016 0 0 0-2.122-2.136C19.505 3.545 12 3.545 12 3.545s-7.505 0-9.377.505A3.017 3.017 0 0 0 .502 6.186C0 8.07 0 12 0 12s0 3.93.502 5.814a3.016 3.016 0 0 0 2.122 2.136c1.871.505 9.376.505 9.376.505s7.505 0 9.377-.505a3.015 3.015 0 0 0 2.122-2.136C24 15.93 24 12 24 12s0-3.93-.502-5.814zM9.545 15.568V8.432L15.818 12l-6.273 3.568z" />
    </svg>
  );

  const socialLinks = [
    { icon: WhatsAppIcon, label: 'واتساب', color: '#25D366', url: 'https://wa.me/966569658212' },
    { icon: Send, label: 'تيليجرام', color: '#0088cc', url: 'https://t.me/+966595755938' },
    { icon: InstagramIcon, label: 'إنستجرام', color: '#E4405F', url: 'https://www.instagram.com/naqshalibtikar?igsh=MWc5dmZvbjltZnMybQ%3D%3D' },
    { icon: YouTubeIcon, label: 'يوتيوب', color: '#FF0000', url: 'https://youtube.com/@naqshalibtikar?si=ORZO7gLZbJG4gEUd' },
    { icon: Facebook, label: 'فيسبوك', color: '#1877F2', url: 'https://www.facebook.com/profile.php?id=61578860236949' },
    { icon: SnapchatIcon, label: 'سناب شات', color: '#FFD600', url: 'https://snapchat.com/add/naqshalibtikar?share_id=eTehwVJfhs4&locale=ar-SA' },
    { icon: XIcon, label: 'إكس', color: '#000000', url: 'https://x.com/naqsh_alibtikar?t=4d_5JJT8PDvjwaTcZy3u6w&s=09' },
    { icon: Briefcase, label: 'لينكد إن', color: '#0A66C2', url: 'https://www.linkedin.com/company/نقش-الإبتكار/' },
    { icon: TikTokIcon, label: 'تيك توك', color: '#000000', url: 'https://www.tiktok.com/@naqshalibtikar' },
  ];

  const SocialCard = ({ icon: Icon, label, color, url }) => (
    <button
      onClick={() => handleLaunch(url)}
      className="group relative bg-white rounded-2xl border border-slate-100 p-6 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-300 hover:scale-105"
    >
      <div
        className="w-fit mx-auto p-4 rounded-xl mb-4 group-hover:scale-110 group-hover:rotate-6 transition-all duration-300"
        style={{
          background: `linear-gradient(135deg, ${color}20, ${color}10)`,
        }}
      >
        <Icon style={{ color }} size={28} />
      </div>
      <p className="font-cairo font-bold text-sm text-center text-[#345247]">
        {label}
      </p>
    </button>
  );

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      {/* Header */}
      <header className="fixed top-0 left-0 right-0 z-50 bg-white/80 backdrop-blur-2xl shadow-lg shadow-black/5">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-20">
            {/* Mobile Menu Button */}
            <button
              onClick={() => setIsDrawerOpen(true)}
              className="lg:hidden text-[#345247] hover:bg-[#34524710] p-2.5 rounded-2xl transition-all duration-300 active:scale-95"
              aria-label="Open menu"
            >
              <Menu size={24} strokeWidth={2.5} />
            </button>

            {/* Desktop Navigation */}
            <nav className="hidden lg:flex items-center gap-1">
              <button
                onClick={() => navigate('/')}
                className="relative px-5 py-2.5 text-[#345247] hover:text-[#345247] font-cairo font-bold text-sm group transition-all duration-300"
              >
                <span className="relative z-10">الخدمات</span>
                <span className="absolute inset-0 bg-gradient-to-r from-[#A3C1A8]/20 to-[#C9A97F]/20 rounded-2xl scale-0 group-hover:scale-100 transition-transform duration-300" />
              </button>
              <button
                onClick={() => navigate('/about')}
                className="relative px-5 py-2.5 text-[#345247] hover:text-[#345247] font-cairo font-bold text-sm group transition-all duration-300"
              >
                <span className="relative z-10">عن نقش</span>
                <span className="absolute inset-0 bg-gradient-to-r from-[#A3C1A8]/20 to-[#C9A97F]/20 rounded-2xl scale-0 group-hover:scale-100 transition-transform duration-300" />
              </button>
              <button
                onClick={() => navigate('/contact')}
                className="relative px-5 py-2.5 text-[#345247] hover:text-[#345247] font-cairo font-bold text-sm group transition-all duration-300"
              >
                <span className="relative z-10">تواصل معنا</span>
                <span className="absolute inset-0 bg-gradient-to-r from-[#A3C1A8]/20 to-[#C9A97F]/20 rounded-2xl scale-0 group-hover:scale-100 transition-transform duration-300" />
              </button>
            </nav>

            {/* Logo */}
            <button
              onClick={() => navigate('/')}
              className="absolute left-1/2 transform -translate-x-1/2 hover:scale-105 transition-all duration-300"
              aria-label="Go to home"
            >
              <img
                src="/icon.png"
                alt="Naqsh Logo"
                className="h-16 sm:h-20 w-auto drop-shadow-lg"
              />
            </button>

            {/* Spacer for desktop */}
            <div className="hidden lg:block w-10"></div>
          </div>
        </div>
      </header>

      {/* App Drawer */}
      <AppDrawer isOpen={isDrawerOpen} onClose={() => setIsDrawerOpen(false)} />

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-28 pb-16">
        {/* Hero Section */}
        <section className="relative mb-16">
          <div className="absolute inset-0 overflow-hidden pointer-events-none">
            <div className="absolute top-10 right-10 w-96 h-96 bg-gradient-to-br from-[#A3C1A8]/20 to-transparent rounded-full blur-3xl animate-pulse" />
            <div className="absolute bottom-10 left-10 w-96 h-96 bg-gradient-to-br from-[#C9A97F]/20 to-transparent rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }} />
          </div>

          <div className="relative z-10 text-center">
            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-6">
              <MessageCircle className="w-5 h-5 text-[#A3C1A8]" />
              <span className="text-[#345247] font-cairo font-bold text-sm">تواصل معنا</span>
            </div>

            <h1 className="text-[#345247] font-cairo font-black text-5xl sm:text-6xl mb-6">
              نسعد بتواصلك معنا
            </h1>

            <p className="text-xl text-[#345247]/70 font-cairo leading-relaxed max-w-2xl mx-auto mb-8">
              نحن هنا للإجابة على استفساراتك وخدمتك في أي وقت
            </p>
          </div>
        </section>

        {/* Contact Methods */}
        <section className="mb-16">
          <div className="grid md:grid-cols-3 gap-6">
            {/* Email Card */}
            <button
              onClick={() => handleLaunch('mailto:support@naqshalibtikar.com')}
              className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-300 hover:scale-105"
            >
              <div className="bg-gradient-to-br from-blue-500 to-cyan-500 p-4 rounded-2xl w-fit mx-auto mb-5 shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                <Mail className="text-white w-8 h-8" />
              </div>
              <h3 className="text-[#345247] font-cairo font-bold text-xl mb-2">
                البريد الإلكتروني
              </h3>
              <p className="text-[#345247]/60 font-cairo text-sm" dir="ltr">
                support@naqshalibtikar.com
              </p>
            </button>

            {/* Phone Card */}
            <button
              onClick={() => handleLaunch('tel:+966569658212')}
              className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-300 hover:scale-105"
            >
              <div className="bg-gradient-to-br from-emerald-500 to-green-500 p-4 rounded-2xl w-fit mx-auto mb-5 shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                <Phone className="text-white w-8 h-8" />
              </div>
              <h3 className="text-[#345247] font-cairo font-bold text-xl mb-2">
                الهاتف
              </h3>
              <p className="text-[#345247]/60 font-cairo text-sm" dir="ltr">
                +966 569 658 212
              </p>
            </button>

            {/* Location Card */}
            <div className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5">
              <div className="bg-gradient-to-br from-amber-500 to-orange-500 p-4 rounded-2xl w-fit mx-auto mb-5 shadow-lg">
                <MapPin className="text-white w-8 h-8" />
              </div>
              <h3 className="text-[#345247] font-cairo font-bold text-xl mb-2">
                الموقع
              </h3>
              <p className="text-[#345247]/60 font-cairo text-sm">
                المنطقة الشرقية، المملكة العربية السعودية
              </p>
            </div>
          </div>
        </section>

        {/* Social Media Section */}
        <section className="mb-16">
          <div className="text-center mb-12">
            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm text-[#345247] font-cairo font-bold px-6 py-3 rounded-full border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-4">
              <Sparkles size={20} className="text-[#A3C1A8]" />
              <span>تابعنا</span>
            </div>
            <h2 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247] mb-4">
              تابعنا على مواقع التواصل
            </h2>
            <p className="text-xl text-[#345247]/60 font-cairo max-w-3xl mx-auto leading-relaxed">
              كن على تواصل دائم معنا عبر منصات التواصل الاجتماعي
            </p>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-4">
            {socialLinks.map((social, index) => (
              <SocialCard
                key={index}
                icon={social.icon}
                label={social.label}
                color={social.color}
                url={social.url}
              />
            ))}
          </div>
        </section>

        {/* CTA Card */}
        <section className="mb-12">
          <div className="relative overflow-hidden bg-gradient-to-br from-[#345247] via-[#345247]/95 to-[#2d453b] rounded-3xl shadow-2xl p-12">
            <div className="absolute inset-0 opacity-20">
              <div className="absolute top-0 right-0 w-96 h-96 bg-gradient-to-br from-white to-transparent rounded-full -translate-y-1/2 translate-x-1/2 animate-pulse" />
              <div className="absolute bottom-0 left-0 w-80 h-80 bg-gradient-to-br from-[#A3C1A8] to-transparent rounded-full translate-y-1/2 -translate-x-1/2 animate-pulse" style={{ animationDelay: '1s' }} />
            </div>

            <div className="relative z-10 text-center">
              <div className="bg-white/20 backdrop-blur-md w-fit mx-auto p-4 rounded-2xl mb-6">
                <Heart className="text-white w-12 h-12" />
              </div>

              <h3 className="text-3xl sm:text-4xl font-cairo font-black text-white mb-4">
                نحن في خدمتك دائماً
              </h3>

              <p className="text-lg text-white/90 font-cairo mb-6 max-w-2xl mx-auto leading-relaxed">
                فريق عمل مؤسسة نقش الابتكار جاهز لخدمتك والإجابة على جميع استفساراتك
              </p>

              <button
                onClick={() => handleLaunch('mailto:support@naqshalibtikar.com')}
                className="group relative inline-flex items-center gap-3 bg-white text-[#345247] font-cairo font-black px-10 py-5 rounded-2xl hover:shadow-2xl hover:scale-105 transition-all duration-300 text-lg overflow-hidden"
              >
                <span className="absolute inset-0 bg-gradient-to-r from-[#A3C1A8] to-white opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
                <span className="relative z-10">راسلنا الآن</span>
                <Mail className="w-6 h-6 relative z-10" />
              </button>
            </div>
          </div>
        </section>

        {/* Copyright Footer */}
        <section>
          <div className="bg-gradient-to-r from-slate-50 via-white to-slate-50 rounded-2xl border border-slate-100 p-6 shadow-sm">
            <div className="flex items-center justify-center gap-3">
              <div className="bg-white p-2.5 rounded-full shadow-md border border-slate-100">
                <Heart className="text-[#345247] w-5 h-5" />
              </div>
              <p className="text-[#345247] font-cairo font-bold text-base">
                جميع الحقوق محفوظة © نقش الابتكار 2025
              </p>
            </div>
          </div>
        </section>
      </main>
    </div>
  );
};

export default ContactUsPage;