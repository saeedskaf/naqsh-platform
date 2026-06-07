import React, { useState, useEffect, useRef } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowRight, RefreshCw, LayoutGrid, Sparkles } from 'lucide-react';
import PostWidget from '../components/PostWidget';
import LoadingWidget, { LoadingSpinner } from '../components/LoadingWidget';
import EmptyWidget from '../components/EmptyWidget';
import ErrorWidget from '../components/ErrorWidget';
import AdBanner from '../components/AdBanner';
import { postsService } from '../services/postsService';
import { advertisementsService } from '../services/advertisementsService';

// Type titles mapping
const TYPE_TITLES = {
  ads: 'الإعلانات',
  articles: 'المقالات',
  volunteer: 'فرص التطوع',
  activities: 'الفعاليات والأنشطة'
};

const TYPE_DESCRIPTIONS = {
  ads: 'تصفح أحدث الإعلانات والعروض المتاحة',
  articles: 'اقرأ مقالات ملهمة ومفيدة من مجتمعنا',
  volunteer: 'اكتشف فرص التطوع وكن جزءاً من التغيير',
  activities: 'شارك في فعالياتنا وأنشطتنا المميزة'
};

const TYPE_COLORS = {
  ads: 'from-purple-500 to-purple-700',
  articles: 'from-blue-500 to-blue-700',
  volunteer: 'from-emerald-500 to-emerald-700',
  activities: 'from-amber-500 to-amber-700'
};

const PostsPage = () => {
  const { type } = useParams();
  const navigate = useNavigate();
  const [posts, setPosts] = useState([]);
  const [advertisements, setAdvertisements] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [page, setPage] = useState(1);
  const [hasMore, setHasMore] = useState(true);
  const [loadingMore, setLoadingMore] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const observerTarget = useRef(null);

  useEffect(() => {
    fetchInitialData();
  }, [type]);

  useEffect(() => {
    const handleScroll = () => {
      setScrolled(window.scrollY > 20);
    };

    window.addEventListener('scroll', handleScroll);
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  useEffect(() => {
    if (!hasMore || loadingMore) return;

    const observer = new IntersectionObserver(
      (entries) => {
        console.log('Intersection detected:', entries[0].isIntersecting, { hasMore, loadingMore }); // Debug log
        if (entries[0].isIntersecting && hasMore && !loadingMore) {
          console.log('Triggering loadMore from observer'); // Debug log
          loadMore();
        }
      },
      { 
        threshold: 0.1,
        rootMargin: '100px' // Start loading before element is fully visible
      }
    );

    const currentTarget = observerTarget.current;
    if (currentTarget) {
      console.log('Observing target element'); // Debug log
      observer.observe(currentTarget);
    }

    return () => {
      if (currentTarget) {
        observer.unobserve(currentTarget);
      }
    };
  }, [hasMore, loadingMore]); // Removed 'page' to prevent unnecessary re-observations

  const fetchInitialData = async () => {
    setLoading(true);
    setError(false);
    setPosts([]);
    setPage(1);
    setHasMore(true);

    try {
      const [postsData, adsData] = await Promise.all([
        postsService.getPosts(1, 15, type),
        advertisementsService.getAdvertisements(),
      ]);

      console.log('Initial posts data:', postsData); // Debug log

      setPosts(postsData.results || []);
      setAdvertisements(adsData);

      // Fixed: Check if there are more pages available
      // The API returns current_page and total_pages
      const hasMorePages = postsData.current_page < postsData.total_pages;
      setHasMore(hasMorePages);

      console.log('Has more pages:', hasMorePages, 'Current:', postsData.current_page, 'Total:', postsData.total_pages); // Debug log

      setLoading(false);
    } catch (err) {
      console.error('Failed to load posts:', err);
      setError(true);
      setLoading(false);
    }
  };

  const loadMore = async () => {
    if (loadingMore || !hasMore) {
      console.log('Load more prevented:', { loadingMore, hasMore }); // Debug log
      return;
    }

    setLoadingMore(true);
    try {
      const nextPage = page + 1;
      console.log('Loading page:', nextPage); // Debug log
      
      const data = await postsService.getPosts(nextPage, 15, type);
      console.log('Loaded page data:', data); // Debug log

      const newPosts = data.results || [];

      if (newPosts.length === 0) {
        setHasMore(false);
        setLoadingMore(false);
        return;
      }

      setPosts((prev) => [...prev, ...newPosts]);
      setPage(nextPage);

      // Fixed: Properly check if there are more pages
      const hasMorePages = data.current_page < data.total_pages;
      setHasMore(hasMorePages);

      console.log('Updated state:', { 
        currentPage: nextPage, 
        newPostsCount: newPosts.length,
        totalPosts: posts.length + newPosts.length,
        hasMore: hasMorePages,
        apiCurrentPage: data.current_page,
        apiTotalPages: data.total_pages
      }); // Debug log
    } catch (err) {
      console.error('Failed to load more posts:', err);
    } finally {
      setLoadingMore(false);
    }
  };

  const handleRefresh = () => {
    window.scrollTo({ top: 0, behavior: 'smooth' });
    fetchInitialData();
  };

  if (loading) return <LoadingWidget />;

  if (error) return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      <Header
        scrolled={scrolled}
        onBackClick={() => navigate('/')}
        onRefreshClick={handleRefresh}
        showRefresh={false}
      />
      <ErrorWidget onRetry={handleRefresh} />
    </div>
  );

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
      {/* Header */}
      <Header
        scrolled={scrolled}
        onBackClick={() => navigate('/')}
        onRefreshClick={handleRefresh}
        showRefresh={true}
      />

      {/* Hero Section */}
      <div className="relative pt-32 pb-12 overflow-hidden">
        {/* Animated Background Elements */}
        <div className="absolute inset-0 overflow-hidden pointer-events-none">
          <div className="absolute top-20 right-10 w-72 h-72 bg-gradient-to-br from-[#A3C1A8]/20 to-transparent rounded-full blur-3xl animate-pulse" />
          <div className="absolute bottom-20 left-10 w-96 h-96 bg-gradient-to-br from-[#C9A97F]/20 to-transparent rounded-full blur-3xl animate-pulse" style={{ animationDelay: '1s' }} />
        </div>

        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          {/* Page Title */}
          <div className="text-center space-y-4 mb-8">
            <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm text-[#345247] font-cairo font-bold px-6 py-3 rounded-full border border-[#345247]/20 shadow-lg text-xl">
              <LayoutGrid size={24} />
              <span>{TYPE_TITLES[type] || 'المنشورات'}</span>
            </div>

            <p className="text-lg text-[#345247]/70 font-cairo max-w-2xl mx-auto leading-relaxed">
              {TYPE_DESCRIPTIONS[type] || 'استعرض جميع المنشورات المتاحة'}
            </p>
          </div>

          {/* Ad Banner */}
          {advertisements.length > 0 && (
            <div className="mb-8">
              <div className="relative bg-white rounded-3xl shadow-xl shadow-black/5 p-6 border border-slate-100 overflow-hidden">
                <div className="absolute top-0 right-0 w-64 h-64 bg-gradient-to-br from-[#A3C1A8]/10 to-transparent rounded-full blur-3xl" />
                <AdBanner items={advertisements} height={80} fontSize={14} />
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Posts Content */}
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-20">
        {posts.length === 0 ? (
          <EmptyWidget />
        ) : (
          <>
            {/* Posts Grid */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {posts.map((post, index) => (
                <div
                  key={post.id}
                  className="animate-fadeIn"
                  style={{ animationDelay: `${index * 50}ms` }}
                >
                  <PostWidget post={post} />
                </div>
              ))}
            </div>

            {/* Loading More Indicator & Observer Target */}
            {hasMore && (
              <div className="mt-12 space-y-4">
                {/* Manual Load More Button */}
                <div className="flex justify-center">
                  <button
                    onClick={loadMore}
                    disabled={loadingMore}
                    className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247] to-[#A3C1A8] text-white font-cairo font-bold px-8 py-4 rounded-2xl shadow-lg hover:shadow-xl transform hover:scale-105 transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100"
                  >
                    {loadingMore ? (
                      <>
                        <LoadingSpinner size="sm" />
                        <span>جاري التحميل...</span>
                      </>
                    ) : (
                      <>
                        <ArrowRight className="rotate-90" size={20} />
                        <span>تحميل المزيد</span>
                      </>
                    )}
                  </button>
                </div>
                
                {/* Intersection Observer Target - now more visible */}
                <div 
                  ref={observerTarget} 
                  className="h-20 flex items-center justify-center"
                  style={{ minHeight: '80px' }}
                >
                  {loadingMore && (
                    <div className="inline-flex items-center gap-3 bg-white px-8 py-4 rounded-2xl shadow-lg border border-slate-100">
                      <LoadingSpinner size="sm" />
                      <span className="text-[#345247] font-cairo font-bold">جاري التحميل التلقائي...</span>
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* End of Posts Message */}
            {!hasMore && posts.length > 0 && (
              <div className="mt-12 text-center">
                <div className="inline-flex items-center gap-3 bg-gradient-to-r from-[#345247]/10 to-[#A3C1A8]/10 px-8 py-4 rounded-2xl border border-[#345247]/20">
                  <Sparkles className="text-[#A3C1A8]" size={20} />
                  <span className="text-[#345247] font-cairo font-bold">
                    لقد وصلت إلى نهاية القائمة
                  </span>
                </div>
              </div>
            )}
          </>
        )}
      </div>
    </div>
  );
};

// Header Component
const Header = ({ scrolled, onBackClick, onRefreshClick, showRefresh }) => (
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
          onClick={onBackClick}
          className="group inline-flex items-center gap-2 text-[#345247] hover:bg-[#34524710] font-cairo font-semibold px-4 py-2.5 rounded-xl transition-all duration-300"
          aria-label="Back to home"
        >
          <ArrowRight className="w-5 h-5 group-hover:translate-x-1 transition-transform" />
          <span className="hidden sm:inline">العودة للرئيسية</span>
        </button>

        {/* Logo */}
        <button
          onClick={onBackClick}
          className="absolute left-1/2 transform -translate-x-1/2 hover:scale-105 transition-all duration-300"
          aria-label="Go to home"
        >
          <img
            src="/icon.png"
            alt="Naqsh Logo"
            className="h-16 sm:h-20 w-auto drop-shadow-lg"
          />
        </button>

        {/* Refresh Button */}
        {showRefresh ? (
          <button
            onClick={onRefreshClick}
            className="group inline-flex items-center gap-2 text-[#345247] hover:bg-[#34524710] font-cairo font-semibold px-4 py-2.5 rounded-xl transition-all duration-300"
            aria-label="Refresh posts"
          >
            <RefreshCw className="w-5 h-5 group-hover:rotate-180 transition-transform duration-500" />
            <span className="hidden sm:inline">تحديث</span>
          </button>
        ) : (
          <div className="w-20" />
        )}
      </div>
    </div>
  </header>
);

export default PostsPage;