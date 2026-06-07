import React, { useState, useEffect } from 'react';
import { useParams, useNavigate, useLocation } from 'react-router-dom';
import { ArrowRight, MapPin, ExternalLink, Share2, Calendar, Tag, Check } from 'lucide-react';
import ImageViewer from '../components/ImageViewer';
import { LoadingSpinner } from '../components/LoadingWidget';
import { formatDate } from '../utils/dateFormatter';
import { postsService } from '../services/postsService';

// Category labels in Arabic
const CATEGORY_LABELS = {
  ads: 'إعلان',
  articles: 'مقال',
  volunteer: 'تطوع',
  activities: 'فعالية'
};

const CATEGORY_COLORS = {
  ads: 'from-purple-500 to-purple-700',
  articles: 'from-blue-500 to-blue-700',
  volunteer: 'from-emerald-500 to-emerald-700',
  activities: 'from-amber-500 to-amber-700'
};

const PostDetailPage = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const location = useLocation();
  const [post, setPost] = useState(location.state?.post || null);
  const [loading, setLoading] = useState(!location.state?.post);
  const [currentImageIndex, setCurrentImageIndex] = useState(0);
  const [showImageViewer, setShowImageViewer] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const [showCopiedToast, setShowCopiedToast] = useState(false);

  useEffect(() => {
    if (!post) {
      fetchPost();
    }
  }, [id]);

  useEffect(() => {
    const handleScroll = () => {
      setScrolled(window.scrollY > 20);
    };

    window.addEventListener('scroll', handleScroll);
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const fetchPost = async () => {
    try {
      const data = await postsService.getPostById(id);
      setPost(data);
      setLoading(false);
    } catch (error) {
      console.error('Failed to load post:', error);
      navigate('/');
    }
  };

  const handleShare = async () => {
    const url = window.location.href;
    try {
      await navigator.clipboard.writeText(url);
      setShowCopiedToast(true);
      setTimeout(() => setShowCopiedToast(false), 3000);
    } catch (err) {
      console.error('Failed to copy URL:', err);
      // Fallback for older browsers
      const textArea = document.createElement('textarea');
      textArea.value = url;
      textArea.style.position = 'fixed';
      textArea.style.opacity = '0';
      document.body.appendChild(textArea);
      textArea.select();
      try {
        document.execCommand('copy');
        setShowCopiedToast(true);
        setTimeout(() => setShowCopiedToast(false), 3000);
      } catch (err) {
        console.error('Fallback copy failed:', err);
      }
      document.body.removeChild(textArea);
    }
  };

  const handleLinkClick = (url) => {
    let finalUrl = url;
    if (
      !url.startsWith('http://') &&
      !url.startsWith('https://') &&
      !url.startsWith('tel:') &&
      !url.startsWith('mailto:')
    ) {
      finalUrl = `https://${url}`;
    }
    window.open(finalUrl, '_blank', 'noopener,noreferrer');
  };

  const renderContentWithLinks = (content) => {
    // URL pattern
    const urlPattern = /https?:\/\/[^\s<>[\]{}|\\^`]+/gi;
    // Email pattern
    const emailPattern = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b/gi;
    // Phone pattern (Saudi numbers)
    const phonePattern = /(?:\+966[\s-]?5|05)[\s-]?\d[\s-]?\d[\s-]?\d[\s-]?\d[\s-]?\d[\s-]?\d[\s-]?\d[\s-]?\d/g;

    const parts = [];
    let lastIndex = 0;

    const matches = [
      ...[...content.matchAll(urlPattern)].map((m) => ({ ...m, type: 'url' })),
      ...[...content.matchAll(emailPattern)].map((m) => ({ ...m, type: 'email' })),
      ...[...content.matchAll(phonePattern)].map((m) => ({ ...m, type: 'phone' })),
    ].sort((a, b) => a.index - b.index);

    matches.forEach((match, i) => {
      // Add text before match
      if (match.index > lastIndex) {
        parts.push(
          <span key={`text-${i}`}>{content.substring(lastIndex, match.index)}</span>
        );
      }

      // Add link
      const text = match[0];
      let href = text;
      if (match.type === 'email') {
        href = `mailto:${text}`;
      } else if (match.type === 'phone') {
        const normalized = text.replace(/[\s-]/g, '');
        href = `tel:${normalized.startsWith('05') ? '+966' + normalized.substring(1) : normalized}`;
      }

      parts.push(
        <button
          key={`link-${i}`}
          onClick={() => handleLinkClick(href)}
          className="text-[#345247] underline decoration-2 font-cairo font-bold hover:text-[#A3C1A8] inline-flex items-center gap-1 transition-colors duration-300 break-all"
        >
          {text}
          <ExternalLink size={16} className="flex-shrink-0" />
        </button>
      );

      lastIndex = match.index + text.length;
    });

    // Add remaining text
    if (lastIndex < content.length) {
      parts.push(<span key="text-end">{content.substring(lastIndex)}</span>);
    }

    return parts.length > 0 ? parts : content;
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50 flex items-center justify-center">
        <div className="text-center space-y-4">
          <LoadingSpinner size="lg" />
          <p className="text-[#345247] font-cairo font-bold text-lg">جاري التحميل...</p>
        </div>
      </div>
    );
  }

  if (!post) return null;

  const images = post.images?.map((img) => img.imageUrl || img.image_url) || [];
  const categoryColor = CATEGORY_COLORS[post.category] || 'from-slate-500 to-slate-700';

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      {/* Header */}
      <header
        className={`fixed top-0 left-0 right-0 z-50 transition-all duration-500 ${scrolled
          ? 'bg-white/80 backdrop-blur-2xl shadow-lg shadow-black/5'
          : 'bg-transparent'
          }`}
      >
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-20">
            {/* Back Button */}
            <button
              onClick={() => navigate(-1)}
              className="group inline-flex items-center gap-2 text-[#345247] hover:bg-[#34524710] font-cairo font-semibold px-4 py-2.5 rounded-xl transition-all duration-300"
              aria-label="Go back"
            >
              <ArrowRight className="w-5 h-5 group-hover:translate-x-1 transition-transform" />
              <span className="hidden sm:inline">رجوع</span>
            </button>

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

            {/* Share Button */}
            <button
              onClick={handleShare}
              className="group inline-flex items-center gap-2 text-[#345247] hover:bg-[#34524710] font-cairo font-semibold px-4 py-2.5 rounded-xl transition-all duration-300"
              aria-label="Share"
            >
              <Share2 className="w-5 h-5 group-hover:scale-110 transition-transform" />
              <span className="hidden sm:inline">مشاركة</span>
            </button>
          </div>
        </div>
      </header>

      {/* Toast Notification */}
      {showCopiedToast && (
        <div className="fixed top-24 left-1/2 transform -translate-x-1/2 z-50 animate-slideDown">
          <div className="bg-gradient-to-r from-[#345247] to-[#2d453b] text-white px-6 py-4 rounded-2xl shadow-2xl flex items-center gap-3 border border-[#A3C1A8]/20">
            <div className="p-1.5 bg-white/20 rounded-full">
              <Check className="w-5 h-5" />
            </div>
            <span className="font-cairo font-bold">تم نسخ الرابط بنجاح</span>
          </div>
        </div>
      )}

      {/* Content */}
      <div className="pt-32 pb-20">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
          {/* Category Badge */}
          <div className="mb-6">
            <div className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247]/10 to-[#A3C1A8]/10 px-4 py-2 rounded-full border border-[#345247]/20">
              <Tag size={18} className="text-[#345247]" />
              <span className="text-[#345247] font-cairo font-bold text-sm">
                {CATEGORY_LABELS[post.category] || 'منشور'}
              </span>
            </div>
          </div>

          {/* Title */}
          <h1 className="text-3xl sm:text-4xl lg:text-5xl font-cairo font-black text-[#345247] leading-tight mb-4 break-words">
            {post.title}
          </h1>

          {/* Short Description */}
          {(post.shortDescription || post.short_description) && (
            <p className="text-xl text-[#345247]/70 font-cairo leading-relaxed mb-8 break-words">
              {post.shortDescription || post.short_description}
            </p>
          )}

          {/* Meta Info */}
          <div className="flex flex-wrap items-center gap-4 mb-8">
            <div className="inline-flex items-center gap-2 bg-white px-4 py-2.5 rounded-xl border border-slate-200 shadow-sm">
              <Calendar className="text-[#345247] w-5 h-5 flex-shrink-0" />
              <span className="text-[#345247] font-cairo font-bold text-sm">
                {formatDate(post.createdAt || post.created_at)}
              </span>
            </div>

            {post.address && (
              <div className="inline-flex items-center gap-2 bg-white px-4 py-2.5 rounded-xl border border-slate-200 shadow-sm">
                {post.category !== 'articles' && (
                  <MapPin className="text-[#345247] w-5 h-5 flex-shrink-0" />
                )}
                <span className="text-[#345247] font-cairo font-bold text-sm break-words">
                  {post.address}
                </span>
              </div>
            )}

          </div>

          {/* Image Slider */}
          {images.length > 0 && (
            <div className="bg-white rounded-3xl shadow-xl shadow-black/5 overflow-hidden mb-8 border border-slate-100">
              <button
                onClick={() => setShowImageViewer(true)}
                className="w-full aspect-video bg-slate-50 relative group"
              >
                <img
                  src={images[currentImageIndex]}
                  alt={`صورة ${currentImageIndex + 1}`}
                  className="w-full h-full object-contain transition-transform duration-500 group-hover:scale-105"
                  onError={(e) => {
                    e.target.src = '/logo.png';
                  }}
                />
                {/* Overlay on hover */}
                <div className="absolute inset-0 bg-black/0 group-hover:bg-black/10 transition-colors duration-300 flex items-center justify-center">
                  <div className="opacity-0 group-hover:opacity-100 transition-opacity duration-300 bg-white/90 backdrop-blur-sm px-6 py-3 rounded-full">
                    <span className="text-[#345247] font-cairo font-bold">عرض الصورة</span>
                  </div>
                </div>
              </button>

              {/* Image Indicators */}
              {images.length > 1 && (
                <div className="flex justify-center gap-2 py-4 bg-slate-50">
                  {images.map((_, index) => (
                    <button
                      key={index}
                      onClick={() => setCurrentImageIndex(index)}
                      className={`transition-all duration-300 rounded-full ${index === currentImageIndex
                        ? 'bg-[#345247] w-10 h-3'
                        : 'bg-slate-300 w-3 h-3 hover:bg-slate-400'
                        }`}
                      aria-label={`الذهاب للصورة ${index + 1}`}
                    />
                  ))}
                </div>
              )}
            </div>
          )}

          {/* Content */}
          <div className="bg-white rounded-3xl shadow-xl shadow-black/5 p-8 sm:p-12 border border-slate-100 overflow-hidden">
            <div className="prose prose-lg max-w-none">
              <div className="text-[#345247] font-cairo text-lg leading-relaxed text-justify whitespace-pre-wrap break-words overflow-wrap-anywhere word-break">
                {renderContentWithLinks(post.content)}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Image Viewer */}
      {showImageViewer && images.length > 0 && (
        <ImageViewer
          images={images}
          initialIndex={currentImageIndex}
          onClose={() => setShowImageViewer(false)}
        />
      )}

      {/* Animation Styles */}
      <style>{`
        @keyframes slideDown {
          0% {
            transform: translate(-50%, -100%);
            opacity: 0;
          }
          100% {
            transform: translate(-50%, 0);
            opacity: 1;
          }
        }
        .animate-slideDown {
          animation: slideDown 0.3s ease-out;
        }
        .word-break {
          word-break: break-word;
          overflow-wrap: break-word;
        }
      `}</style>
    </div>
  );
};

export default PostDetailPage;