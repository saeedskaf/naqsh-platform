import React, { useCallback, memo } from 'react';
import { Radio } from 'lucide-react';
import { useNavigate } from 'react-router-dom';

const AdBanner = ({
  items = [],
  height = 90,
  fontSize = 16,
  scrollDirection = 'rtl',
}) => {
  const navigate = useNavigate();

  if (!items.length) return null;

  // Double the items for seamless infinite scroll
  const doubledItems = [...items, ...items];
  const animationDuration = Math.max(items.length * 8, 20);
  const animName = scrollDirection === 'rtl' ? 'scroll-rtl' : 'scroll-ltr';

  const handleAdClick = useCallback((ad) => {
    const postId = ad.post || ad.postId || ad.post_id || ad.id;

    if (!postId) {
      console.error('No post ID found for ad:', ad);
      return;
    }

    navigate(`/post/${postId}`);
  }, [navigate]);

  return (
    <div
      className="relative rounded-3xl overflow-hidden border border-[#345247]/10 shadow-lg"
      style={{ height: `${height}px` }}
    >
      {/* Background Gradient */}
      <div className="absolute inset-0 bg-gradient-to-r from-[#345247]/5 via-[#A3C1A8]/5 to-[#345247]/5" />

      {/* Shimmer Effect */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div
          className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent -skew-x-12"
          style={{ animation: 'shimmer 3s infinite', width: '200%', left: '-100%' }}
        />
      </div>

      <div className="flex items-center h-full relative">
        {/* Radio Icon */}
        <div className="flex items-center justify-center px-6 flex-shrink-0 z-10">
          <div className="relative">
            <div className="absolute inset-0 bg-gradient-to-br from-[#A3C1A8] to-[#345247] rounded-2xl blur-xl opacity-60 animate-pulse" />
            <div className="relative bg-gradient-to-br from-[#345247] to-[#2d453b] rounded-2xl p-3 shadow-xl">
              <Radio className="text-white" size={height > 70 ? 24 : 18} />
            </div>
          </div>
        </div>

        {/* Scrolling Container */}
        <div className="flex-1 overflow-hidden relative" dir="ltr">
          <div
            className="h-full inline-flex whitespace-nowrap will-change-transform"
            style={{
              width: 'max-content',
              animation: `${animName} ${animationDuration}s linear infinite`,
            }}
          >
            {doubledItems.map((ad, idx) => (
              <AdItem
                key={`ad-${idx}-${ad.id ?? ''}`}
                ad={ad}
                fontSize={fontSize}
                onClick={handleAdClick}
              />
            ))}
          </div>
        </div>

        {/* Edge Gradients */}
        <div className="absolute left-0 top-0 bottom-0 w-20 bg-gradient-to-r from-white/80 to-transparent pointer-events-none z-20" />
        <div className="absolute right-0 top-0 bottom-0 w-20 bg-gradient-to-l from-white/80 to-transparent pointer-events-none z-20" />
      </div>

      <style>{`
        @keyframes shimmer {
          0%   { transform: translateX(-100%) skewX(-12deg); }
          100% { transform: translateX(100%)  skewX(-12deg); }
        }
        @keyframes scroll-rtl {
          0%   { transform: translateX(0); }
          100% { transform: translateX(-50%); }
        }
        @keyframes scroll-ltr {
          0%   { transform: translateX(-50%); }
          100% { transform: translateX(0); }
        }
      `}</style>
    </div>
  );
};

const AdItem = memo(({ ad, fontSize, onClick }) => (
  <button
    onClick={() => onClick(ad)}
    className="inline-flex items-center gap-3 mx-6 px-6 py-3 bg-white/60 backdrop-blur-sm rounded-2xl border border-[#345247]/10 active:scale-95 transition-transform duration-150 flex-shrink-0 cursor-pointer"
    style={{ minWidth: '280px' }}
    aria-label={`View advertisement: ${ad?.text || ''}`}
  >
    <span
      className="text-[#345247] font-cairo font-bold"
      style={{ fontSize: `${fontSize}px` }}
      dir="auto"
      lang={ad?.lang || 'ar'}
    >
      <bdi>{ad?.text}</bdi>
    </span>
  </button>
));

AdItem.displayName = 'AdItem';

export default AdBanner;