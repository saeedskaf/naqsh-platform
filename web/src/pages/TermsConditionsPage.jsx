import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  FileText,
  Info,
  Grid,
  UserPlus,
  FileCheck,
  Megaphone,
  Copyright,
  AlertTriangle,
  RefreshCw,
  Scale,
  Briefcase,
  CreditCard,
  MapPin,
  Sparkles,
  CheckCircle,
  Menu
} from 'lucide-react';
import AppDrawer from '../components/AppDrawer';

const TermsConditionsPage = () => {
  const navigate = useNavigate();
  const [isDrawerOpen, setIsDrawerOpen] = useState(false);

  const sections = [
    {
      icon: Info,
      title: 'المقدمة والتعريفات',
      content: 'تُحدد هذه الشروط والأحكام العلاقة القانونية بين مؤسسة نقش الابتكار والمستخدمين الكرام لتطبيق نقش الابتكار، ويُعد استخدام التطبيق أو أي من خدماته موافقة صريحة على الالتزام بجميع ما ورد في هذه الشروط.',
      gradient: 'from-pink-500 to-rose-500'
    },
    {
      icon: Grid,
      title: 'الخدمات المقدمة',
      content: 'يُقدّم تطبيق نقش الابتكار خدمات مجتمعية وإعلامية رقمية تشمل: عرض الفعاليات والأنشطة المحلية، فرص التطوع، المقالات، والإعلانات.',
      gradient: 'from-blue-500 to-cyan-500'
    },
    {
      icon: UserPlus,
      title: 'التسجيل والحسابات',
      content: 'يلتزم المستخدم عند التسجيل بتقديم معلومات صحيحة وكاملة ومحدثة، ويُحظر استخدام بيانات مضللة أو انتحال هوية أشخاص أو جهات أخرى. للمؤسسة الحق في تعليق أو حذف أي حساب في حال مخالفة الشروط أو الأنظمة المرعية في المملكة العربية السعودية.',
      gradient: 'from-emerald-500 to-green-500'
    },
    {
      icon: FileCheck,
      title: 'المحتوى والمشاركات',
      content: 'يتحمل المستخدم المسؤولية الكاملة عن أي محتوى يقوم بنشره أو مشاركته داخل التطبيق، ويُمنع نشر أي محتوى مخالف للشريعة الإسلامية أو الأنظمة السعودية أو الآداب العامة. تحتفظ المؤسسة بحق حذف أو تعديل أي محتوى ترى أنه مخالف دون إشعار مسبق.',
      gradient: 'from-amber-500 to-orange-500'
    },
    {
      icon: Megaphone,
      title: 'الإعلانات والراعيات',
      content: 'تُعرض الإعلانات داخل التطبيق وفق تراخيص رسمية صادرة من وزارة الإعلام، ولا تتحمل المؤسسة أي مسؤولية عن محتوى الإعلانات أو المنتجات المعروضة من قبل أطراف ثالثة. كما يُمنع على المستخدمين نشر إعلانات شخصية أو تجارية دون موافقة المؤسسة.',
      gradient: 'from-purple-500 to-indigo-500'
    },
    {
      icon: Copyright,
      title: 'الملكية الفكرية',
      content: 'جميع حقوق الملكية الفكرية، بما في ذلك التصاميم والشعارات والمحتوى النصي والمرئي والبرمجي، تعود ملكيتها الكاملة لمؤسسة نقش الابتكار، ويحظر نسخ أو إعادة توزيع أي جزء منها دون إذن كتابي مسبق من المؤسسة.',
      gradient: 'from-red-500 to-pink-500'
    },
    {
      icon: AlertTriangle,
      title: 'إخلاء المسؤولية',
      content: 'لا تتحمل المؤسسة أي مسؤولية عن الأضرار المباشرة أو غير المباشرة الناتجة عن استخدام التطبيق أو أي من محتوياته، كما لا تضمن المؤسسة استمرارية الخدمة دون انقطاع، أو خلوها من الأخطاء التقنية.',
      gradient: 'from-yellow-500 to-amber-500'
    },
    {
      icon: RefreshCw,
      title: 'التعديلات على الشروط',
      content: 'تحتفظ مؤسسة نقش الابتكار بحق تعديل أو تحديث هذه الشروط في أي وقت، ويُعد استمرار المستخدم في استخدام التطبيق بعد نشر التعديلات موافقة ضمنية على الشروط المعدّلة.',
      gradient: 'from-teal-500 to-cyan-500'
    },
    {
      icon: Scale,
      title: 'القانون المعمول به والاختصاص القضائي',
      content: 'تخضع هذه الشروط والأحكام لأنظمة المملكة العربية السعودية ولوائح وزارة التجارة ووزارة الإعلام، ويكون الاختصاص القضائي للمحاكم السعودية في المنطقة الشرقية.',
      gradient: 'from-indigo-500 to-purple-500'
    }
  ];

  const SectionCard = ({ icon: Icon, title, content, gradient }) => (
    <div className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-300">
      <div className="flex items-center gap-4 mb-6">
        <div className={`bg-gradient-to-br ${gradient} p-4 rounded-2xl shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300`}>
          <Icon className="text-white w-7 h-7" />
        </div>
        <h3 className="text-[#345247] font-cairo font-black text-2xl">{title}</h3>
      </div>

      <div className="bg-gradient-to-br from-slate-50 to-transparent rounded-2xl p-6">
        <p className="text-[#345247]/90 font-cairo font-medium text-base text-justify leading-relaxed">
          {content}
        </p>
      </div>
    </div>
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
          {/* Animated Background */}
          <div className="absolute inset-0 overflow-hidden pointer-events-none">
            <div className="absolute top-10 right-10 w-96 h-96 bg-gradient-to-br from-[#A3C1A8]/20 to-transparent rounded-full blur-3xl animate-pulse" />
            <div className="absolute bottom-10 left-10 w-96 h-96 bg-gradient-to-br from-[#C9A97F]/20 to-transparent rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }} />
          </div>

          <div className="relative z-10 text-center">
            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg shadow-[#345247]/5 mb-6">
              <FileText className="w-5 h-5 text-[#A3C1A8]" />
              <span className="text-[#345247] font-cairo font-bold text-sm">الشروط والأحكام</span>
            </div>

            <h1 className="text-[#345247] font-cairo font-black text-5xl sm:text-6xl mb-6">
              الشروط والأحكام
            </h1>

            <p className="text-xl text-[#345247]/70 font-cairo leading-relaxed max-w-2xl mx-auto">
              شروط استخدام التطبيق والخدمات
            </p>
          </div>
        </section>

        {/* Acceptance Statement */}
        <section className="mb-16">
          <div className="bg-gradient-to-br from-[#345247] via-[#345247]/95 to-[#2d453b] rounded-3xl shadow-2xl p-10 relative overflow-hidden">
            {/* Animated Background */}
            <div className="absolute inset-0 opacity-10">
              <div className="absolute top-0 right-0 w-96 h-96 bg-gradient-to-br from-white to-transparent rounded-full -translate-y-1/2 translate-x-1/2" />
            </div>

            <div className="relative z-10 text-center">
              <div className="bg-white/20 backdrop-blur-md w-fit mx-auto p-4 rounded-2xl mb-6">
                <CheckCircle className="text-white w-12 h-12" />
              </div>
              <p className="text-white font-cairo font-bold text-xl sm:text-2xl leading-relaxed max-w-4xl mx-auto">
                استخدامك للتطبيق يعني موافقتك الكاملة على جميع الشروط والأحكام الواردة في هذه الصفحة
              </p>
            </div>
          </div>
        </section>

        {/* Terms Sections */}
        <section className="mb-16 space-y-6">
          {sections.map((section, index) => (
            <SectionCard
              key={index}
              icon={section.icon}
              title={section.title}
              content={section.content}
              gradient={section.gradient}
            />
          ))}
        </section>

        {/* Legal Information */}
        <section className="mb-12">
          <div className="bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5">
            <div className="flex items-center gap-4 mb-8">
              <div className="bg-gradient-to-br from-emerald-500 to-green-500 p-4 rounded-2xl shadow-lg">
                <Briefcase className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">الإشعار القانوني والبيانات الرسمية</h3>
            </div>

            <div className="space-y-4">
              <div className="bg-gradient-to-r from-slate-50 to-transparent rounded-2xl p-6 border border-slate-100">
                <div className="flex items-center gap-4">
                  <div className="bg-white p-3 rounded-xl shadow-md border border-slate-100">
                    <Briefcase className="text-[#345247] w-6 h-6" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[#345247] font-cairo font-bold text-base mb-1">
                      السجل التجاري
                    </p>
                    <p className="text-[#345247]/70 font-cairo font-semibold text-sm">
                      7050922405
                    </p>
                  </div>
                </div>
              </div>

              <div className="bg-gradient-to-r from-slate-50 to-transparent rounded-2xl p-6 border border-slate-100">
                <div className="flex items-center gap-4">
                  <div className="bg-white p-3 rounded-xl shadow-md border border-slate-100">
                    <CreditCard className="text-[#345247] w-6 h-6" />
                  </div>
                  <div className="flex-1">
                    <p className="text-[#345247] font-cairo font-bold text-base mb-1">
                      الترخيص الإعلامي
                    </p>
                    <p className="text-[#345247]/70 font-cairo font-semibold text-sm">
                      161382
                    </p>
                  </div>
                </div>
              </div>

              <div className="bg-gradient-to-r from-slate-50 to-transparent rounded-2xl p-6 border border-slate-100">
                <div className="flex items-start gap-4">
                  <div className="bg-white p-3 rounded-xl shadow-md border border-slate-100">
                    <MapPin className="text-[#345247] w-6 h-6" />
                  </div>
                  <p className="flex-1 text-[#345247]/90 font-cairo font-semibold text-base text-right pt-2 leading-relaxed">
                    تخضع هذه الشروط لأنظمة المملكة العربية السعودية ولوائح وزارة التجارة ووزارة الإعلام.
                  </p>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Important Notice */}
        <section className="mb-12">
          <div className="bg-gradient-to-r from-amber-50 to-orange-50 rounded-3xl border-2 border-amber-200 p-8">
            <div className="flex items-start gap-4">
              <div className="bg-gradient-to-br from-amber-500 to-orange-500 p-3 rounded-xl shadow-lg flex-shrink-0">
                <AlertTriangle className="text-white w-7 h-7" />
              </div>
              <div>
                <h4 className="text-[#345247] font-cairo font-black text-xl mb-3">
                  تنويه هام
                </h4>
                <p className="text-[#345247]/90 font-cairo font-medium text-base text-justify leading-relaxed">
                  يُرجى قراءة هذه الشروط والأحكام بعناية قبل استخدام التطبيق. إذا كنت لا توافق على أي من هذه الشروط، يُرجى التوقف عن استخدام التطبيق فوراً.
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Copyright Footer */}
        <section>
          <div className="bg-gradient-to-r from-slate-50 via-white to-slate-50 rounded-2xl border border-slate-100 p-6 shadow-sm">
            <div className="flex flex-col items-center gap-2">
              <div className="bg-white p-2.5 rounded-full shadow-md border border-slate-100">
                <Sparkles className="text-[#345247] w-5 h-5" />
              </div>
              <p className="text-[#345247] font-cairo font-bold text-base text-center">
                جميع الحقوق محفوظة © مؤسسة نقش الابتكار 2025
              </p>
              <p className="text-[#345247]/70 font-cairo font-semibold text-sm text-center">
                المملكة العربية السعودية
              </p>
            </div>
          </div>
        </section>
      </main>
    </div>
  );
};

export default TermsConditionsPage;