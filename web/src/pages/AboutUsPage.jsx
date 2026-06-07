import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Eye,
  Rocket,
  Lightbulb,
  Megaphone,
  Briefcase,
  CreditCard,
  Copyright,
  Sparkles,
  Users,
  Heart,
  Star,
  Menu
} from 'lucide-react';
import AppDrawer from '../components/AppDrawer';

const AboutUsPage = () => {
  const navigate = useNavigate();
  const [isDrawerOpen, setIsDrawerOpen] = useState(false);

  const values = [
    {
      icon: Heart,
      title: 'الشغف والإبداع',
      description: 'نؤمن بقوة الإبداع والشغف في صنع التغيير الإيجابي',
      color: 'from-pink-500 to-rose-500'
    },
    {
      icon: Users,
      title: 'العمل الجماعي',
      description: 'نبني مجتمعاً متعاوناً يدعم بعضه البعض',
      color: 'from-blue-500 to-cyan-500'
    },
    {
      icon: Star,
      title: 'التميز والجودة',
      description: 'نسعى دائماً لتقديم أفضل تجربة لمجتمعنا',
      color: 'from-amber-500 to-orange-500'
    }
  ];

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
            <h2 className="text-[#345247] font-cairo font-black text-4xl sm:text-5xl mb-5">
              نقش الابتكار
            </h2>

            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg shadow-[#345247]/5">
              <Sparkles className="w-5 h-5 text-[#A3C1A8]" />
              <p className="text-[#345247] font-cairo font-bold text-base sm:text-lg">
                معك نبدأ رحلة الإبداع والتأثير
              </p>
              <Sparkles className="w-5 h-5 text-[#A3C1A8]" />
            </div>
          </div>
        </section>

        {/* Vision & Mission Grid */}
        <section className="grid lg:grid-cols-2 gap-6 mb-16">
          {/* Vision */}
          <div className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-500">
            <div className="flex items-center gap-4 mb-6">
              <div className="bg-gradient-to-br from-pink-500 to-rose-500 p-4 rounded-2xl shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                <Eye className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">رؤيتنا</h3>
            </div>

            <div className="bg-gradient-to-br from-slate-50 to-transparent rounded-2xl p-6">
              <p className="text-[#345247]/90 font-cairo font-medium text-lg text-justify leading-relaxed">
                نسعى ان نكون الوجهة الرقمية الرائدة في المملكة لتمكين المؤسسات والافراد من نشر فعالياتهم ومبادراتهم ومحتواهم الإعلامي والتطوعي والثقافي ضمن بيئة متكاملة وموثوقة تعزز المشاركة المجتمعية.
              </p>
            </div>
          </div>

          {/* Mission */}
          <div className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-500">
            <div className="flex items-center gap-4 mb-6">
              <div className="bg-gradient-to-br from-blue-500 to-cyan-500 p-4 rounded-2xl shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                <Rocket className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">رسالتنا</h3>
            </div>

            <div className="space-y-4">
              {/* Mission Item 1 */}
              <div className="bg-gradient-to-br from-slate-50 to-transparent rounded-2xl p-5 border border-slate-100 hover:border-slate-200 transition-all duration-300">
                <div className="flex items-start justify-between gap-3 mb-3">
                  <h4 className="text-[#345247] font-cairo font-bold text-lg flex-1 text-right">
                    في نقش... نعيش روح المبادرة
                  </h4>
                  <div className="bg-gradient-to-br from-amber-500/20 to-orange-500/20 p-2.5 rounded-xl flex-shrink-0">
                    <Lightbulb className="text-[#345247] w-5 h-5" />
                  </div>
                </div>
                <p className="text-[#345247]/85 font-cairo font-medium text-base text-justify leading-relaxed">
                  مبادرة شبابية تصنع أثرا ملموسا في المجتمع معرفيًا وثقافيًا، من خلال تحفيز المواهب والمبادرات للمشاركة والتأثير.
                </p>
              </div>

              {/* Mission Item 2 */}
              <div className="bg-gradient-to-br from-[#A3C1A8]/10 to-[#345247]/5 rounded-2xl p-5 border-2 border-[#345247]/20 shadow-sm">
                <div className="flex items-start justify-between gap-3">
                  <h4 className="text-[#345247] font-cairo font-bold text-lg flex-1 text-right">
                    مع نقش... كن صوت المجتمع
                  </h4>
                  <div className="bg-white p-2.5 rounded-xl flex-shrink-0 shadow-sm">
                    <Megaphone className="text-[#345247] w-5 h-5" />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Values Section */}
        <section className="mb-16">
          <div className="text-center mb-12">
            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm text-[#345247] font-cairo font-bold px-6 py-3 rounded-full border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-4">
              <Sparkles size={20} className="text-[#A3C1A8]" />
              <span>قيمنا</span>
            </div>
            <h3 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247] mb-4">
              ما نؤمن به
            </h3>
            <p className="text-xl text-[#345247]/60 font-cairo max-w-3xl mx-auto leading-relaxed">
              القيم التي تحرك عملنا وتوجه مسيرتنا نحو التميز والإبداع
            </p>
          </div>

          <div className="grid md:grid-cols-3 gap-6">
            {values.map((value, index) => (
              <div
                key={index}
                className="group relative bg-white rounded-3xl p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-500 hover:scale-105 border border-slate-100"
              >
                <div className={`inline-flex p-4 bg-gradient-to-br ${value.color} rounded-2xl shadow-lg mb-5 group-hover:scale-110 group-hover:rotate-6 transition-all duration-300`}>
                  <value.icon className="w-7 h-7 text-white" />
                </div>
                <h4 className="text-[#345247] font-cairo font-black text-xl mb-3">
                  {value.title}
                </h4>
                <p className="text-[#345247]/70 font-cairo text-base leading-relaxed">
                  {value.description}
                </p>
              </div>
            ))}
          </div>
        </section>

        {/* Legal Info Section */}
        <section className="mb-12">
          <div className="bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5">
            <div className="flex items-center gap-4 mb-8">
              <div className="bg-gradient-to-br from-emerald-500 to-green-500 p-4 rounded-2xl shadow-lg">
                <Briefcase className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">المعلومات القانونية</h3>
            </div>

            <div className="grid md:grid-cols-2 gap-4">
              {/* Commercial Registry */}
              <div className="group bg-gradient-to-r from-slate-50 to-transparent rounded-2xl p-6 border border-slate-100 hover:border-slate-200 transition-all duration-300 hover:shadow-lg">
                <div className="flex items-center justify-between gap-4">
                  <div className="flex items-center gap-3">
                    <div className="bg-white p-3 rounded-xl shadow-md border border-slate-100">
                      <Briefcase className="text-[#345247] w-6 h-6" />
                    </div>
                    <span className="text-[#345247] font-cairo font-bold text-lg">
                      السجل التجاري
                    </span>
                  </div>
                  <div className="bg-gradient-to-r from-[#345247]/10 to-[#A3C1A8]/10 rounded-xl px-5 py-3 border border-[#345247]/20 shadow-sm">
                    <span className="text-[#345247] font-cairo font-black text-lg">7050922405</span>
                  </div>
                </div>
              </div>

              {/* Media License */}
              <div className="group bg-gradient-to-r from-slate-50 to-transparent rounded-2xl p-6 border border-slate-100 hover:border-slate-200 transition-all duration-300 hover:shadow-lg">
                <div className="flex items-center justify-between gap-4">
                  <div className="flex items-center gap-3">
                    <div className="bg-white p-3 rounded-xl shadow-md border border-slate-100">
                      <CreditCard className="text-[#345247] w-6 h-6" />
                    </div>
                    <span className="text-[#345247] font-cairo font-bold text-lg">
                      الترخيص الإعلامي
                    </span>
                  </div>
                  <div className="bg-gradient-to-r from-[#A3C1A8]/10 to-[#345247]/10 rounded-xl px-5 py-3 border border-[#345247]/20 shadow-sm">
                    <span className="text-[#345247] font-cairo font-black text-lg">161382</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Copyright Footer */}
        <section>
          <div className="bg-gradient-to-r from-slate-50 via-white to-slate-50 rounded-2xl border border-slate-100 p-6 shadow-sm">
            <div className="flex items-center justify-center gap-3">
              <div className="bg-white p-2.5 rounded-full shadow-md border border-slate-100">
                <Copyright className="text-[#345247] w-5 h-5" />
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

export default AboutUsPage;