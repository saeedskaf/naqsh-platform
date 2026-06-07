import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Shield,
  Info,
  FileText,
  Lock,
  User,
  Cookie,
  RefreshCw,
  Briefcase,
  CreditCard,
  MapPin,
  CheckCircle,
  AlertCircle,
  Sparkles,
  Menu
} from 'lucide-react';
import AppDrawer from '../components/AppDrawer';

const PrivacyPolicyPage = () => {
  const navigate = useNavigate();
  const [isDrawerOpen, setIsDrawerOpen] = useState(false);

  const sections = [
    {
      icon: Info,
      title: 'المقدمة والتعريفات',
      content: 'مرحباً بكم في تطبيق نقش الابتكار. تصف سياسة الخصوصية هذه كيفية جمع واستخدام وحماية المعلومات الشخصية الخاصة بالمستخدمين.',
      note: 'المستخدم: أي شخص يستخدم التطبيق أو يسجل فيه.'
    },
    {
      icon: FileText,
      title: 'جمع المعلومات',
      content: 'نقوم بجمع المعلومات التي تقدم عند التسجيل او التواصل معنا، ولا نقوم بجمع أي بيانات غير ضرورية او دون موافقة المستخدم.'
    },
    {
      icon: Lock,
      title: 'حماية المعلومات',
      content: 'نستخدم تقنيات وإجراءات أمان لحماية بيانات المستخدمين من الوصول أو التعديل غير المصرح به، ونراجع أنظمة الأمان بشكل دوري للحفاظ على سرية المعلومات.',
      note: 'تلتزم مؤسسة نقش الابتكار بتطبيق أحكام نظام حماية البيانات الشخصية الصادر في المملكة العربية السعودية.'
    },
    {
      icon: Cookie,
      title: 'ملفات تعريف الارتباط (Cookies)',
      content: 'نستخدم ملفات تعريف الارتباط لتحسين الأداء وتخصيص تجربة الاستخدام.'
    },
    {
      icon: RefreshCw,
      title: 'التحديثات على السياسة',
      content: 'قد يتم تعديل هذه السياسة من وقت لآخر بما يتوافق مع التحديثات التنظيمية أو التقنية، وسيتم اشعار المستخدم عند اجراء أي تغييرات جوهرية.',
      note: 'تخضع هذه السياسة لأنظمة المملكة العربية السعودية، ويعد استخدام التطبيق موافقة ضمنية على احكامها.'
    }
  ];

  const usagePoints = [
    'تخصيص تجربة الاستخدام وتحسين المحتوى المعروض',
    'إرسال إشعارات حول الفعاليات والأنشطة الجديدة',
    'التواصل مع المستخدم عند الضرورة، مثل التحديثات الهامة او الاستفسارات',
    'الامتثال للأنظمة والقوانين السارية في المملكة العربية السعودية'
  ];

  const userRights = [
    'طلب تصحيح او حذف بياناته',
    'التواصل معنا لطرح أي استفسار بخصوص البيانات الشخصية',
    'سحب الموافقة على معالجة البيانات في أي وقت'
  ];

  const SectionCard = ({ icon: Icon, title, content, note, gradient }) => (
    <div className="group bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5 hover:shadow-2xl hover:shadow-black/10 transition-all duration-300">
      <div className="flex items-center gap-4 mb-6">
        <div className={`bg-gradient-to-br ${gradient} p-4 rounded-2xl shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300`}>
          <Icon className="text-white w-7 h-7" />
        </div>
        <h3 className="text-[#345247] font-cairo font-black text-2xl">{title}</h3>
      </div>

      <div className="bg-gradient-to-br from-slate-50 to-transparent rounded-2xl p-6 mb-4">
        <p className="text-[#345247]/90 font-cairo font-medium text-base text-justify leading-relaxed">
          {content}
        </p>
      </div>

      {note && (
        <div className="bg-gradient-to-r from-[#A3C1A8]/10 to-[#345247]/5 rounded-xl p-4 border border-[#345247]/10">
          <div className="flex items-start gap-3">
            <AlertCircle className="text-[#345247] w-5 h-5 flex-shrink-0 mt-0.5" />
            <p className="text-[#345247]/90 font-cairo font-semibold text-sm text-right leading-relaxed">
              {note}
            </p>
          </div>
        </div>
      )}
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
              <Shield className="w-5 h-5 text-[#A3C1A8]" />
              <span className="text-[#345247] font-cairo font-bold text-sm">سياسة الخصوصية</span>
            </div>

            <h1 className="text-[#345247] font-cairo font-black text-5xl sm:text-6xl mb-6">
              سياسة الخصوصية
            </h1>

            <p className="text-xl text-[#345247]/70 font-cairo leading-relaxed max-w-2xl mx-auto">
              نحمي خصوصيتك ونحترم بياناتك
            </p>
          </div>
        </section>

        {/* Commitment Statement */}
        <section className="mb-16">
          <div className="bg-gradient-to-br from-[#345247] via-[#345247]/95 to-[#2d453b] rounded-3xl shadow-2xl p-10 relative overflow-hidden">
            {/* Animated Background */}
            <div className="absolute inset-0 opacity-10">
              <div className="absolute top-0 right-0 w-96 h-96 bg-gradient-to-br from-white to-transparent rounded-full -translate-y-1/2 translate-x-1/2" />
            </div>

            <div className="relative z-10 text-center">
              <div className="bg-white/20 backdrop-blur-md w-fit mx-auto p-4 rounded-2xl mb-6">
                <Shield className="text-white w-12 h-12" />
              </div>
              <p className="text-white font-cairo font-bold text-xl sm:text-2xl leading-relaxed max-w-4xl mx-auto">
                تلتزم مؤسسة نقش الابتكار بحماية خصوصية بيانات المستخدمين وعدم مشاركتها مع أي جهة خارجية إلا بموافقة المستخدم أو في الحالات التي يفرضها القانون.
              </p>
            </div>
          </div>
        </section>

        {/* Policy Sections */}
        <section className="mb-16 space-y-6">
          {sections.map((section, index) => (
            <SectionCard
              key={index}
              icon={section.icon}
              title={section.title}
              content={section.content}
              note={section.note}
              gradient={
                index === 0 ? 'from-pink-500 to-rose-500' :
                  index === 1 ? 'from-blue-500 to-cyan-500' :
                    index === 2 ? 'from-emerald-500 to-green-500' :
                      index === 3 ? 'from-amber-500 to-orange-500' :
                        'from-purple-500 to-indigo-500'
              }
            />
          ))}
        </section>

        {/* Information Usage */}
        <section className="mb-16">
          <div className="bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5">
            <div className="flex items-center gap-4 mb-8">
              <div className="bg-gradient-to-br from-blue-500 to-cyan-500 p-4 rounded-2xl shadow-lg">
                <FileText className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">استخدام المعلومات</h3>
            </div>

            <div className="space-y-3">
              {usagePoints.map((point, index) => (
                <div key={index} className="bg-gradient-to-r from-slate-50 to-transparent rounded-xl p-4 flex items-start gap-4">
                  <div className="bg-gradient-to-br from-blue-500 to-cyan-500 rounded-full w-8 h-8 flex items-center justify-center flex-shrink-0 shadow-md">
                    <span className="text-white font-cairo font-bold text-sm">{index + 1}</span>
                  </div>
                  <p className="flex-1 text-[#345247]/90 font-cairo font-medium text-base text-right pt-1">
                    {point}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* User Rights */}
        <section className="mb-16">
          <div className="bg-white rounded-3xl border border-slate-100 p-8 shadow-lg shadow-black/5">
            <div className="flex items-center gap-4 mb-8">
              <div className="bg-gradient-to-br from-purple-500 to-indigo-500 p-4 rounded-2xl shadow-lg">
                <User className="text-white w-7 h-7" />
              </div>
              <h3 className="text-[#345247] font-cairo font-black text-3xl">حقوق المستخدم</h3>
            </div>

            <div className="bg-gradient-to-br from-slate-50 to-transparent rounded-2xl p-6 mb-6">
              <p className="text-[#345247] font-cairo font-bold text-lg mb-4 text-right">
                يحق للمستخدم ما يلي:
              </p>
            </div>

            <div className="space-y-3">
              {userRights.map((right, index) => (
                <div key={index} className="bg-gradient-to-r from-slate-50 to-transparent rounded-xl p-5 flex items-center gap-4 border border-slate-100 hover:border-slate-200 transition-colors duration-300">
                  <p className="flex-1 text-[#345247]/90 font-cairo font-semibold text-base text-right">
                    {right}
                  </p>
                  <div className="bg-gradient-to-br from-purple-500/20 to-indigo-500/20 p-2.5 rounded-xl flex-shrink-0">
                    <CheckCircle className="text-[#345247] w-6 h-6" />
                  </div>
                </div>
              ))}
            </div>
          </div>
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
                    تخضع هذه السياسة لأنظمة المملكة العربية السعودية ولوائح وزارة التجارة ووزارة الإعلام.
                  </p>
                </div>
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

export default PrivacyPolicyPage;