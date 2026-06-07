import React from 'react';
import { BrowserRouter as Router, Routes, Route, useNavigate, Navigate, useLocation } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import { Loader } from 'lucide-react';

// Pages
import HomePage from './pages/HomePage';
import LoginPage from './pages/LoginPage';
import SendResetCodePage from './pages/SendResetCodePage';
import VerifyResetCodePage from './pages/VerifyResetCodePage';
import PostDetailPage from './pages/PostDetailPage';
import PostsPage from './pages/PostsPage';
import CreatePostPage from './pages/CreatePostPage';
import AboutUsPage from './pages/AboutUsPage';
import ContactUsPage from './pages/ContactUsPage';
import PrivacyPolicyPage from './pages/PrivacyPolicyPage';
import TermsConditionsPage from './pages/TermsConditionsPage';

// ProtectedRoute Component
const ProtectedRoute = ({ children }) => {
  const { isAuthenticated, loading } = useAuth();
  const location = useLocation();

  if (loading) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50 flex items-center justify-center">
        <div className="text-center space-y-4">
          <Loader className="w-12 h-12 text-[#345247] animate-spin mx-auto" />
          <p className="text-[#345247] font-cairo font-bold text-lg">جاري التحميل...</p>
        </div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }

  return children;
};

// 404 Not Found Page Component
const NotFoundPage = () => {
  const navigate = useNavigate();

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50 flex items-center justify-center">
      <div className="text-center">
        <h1 className="text-9xl font-cairo font-black text-[#345247] mb-4">404</h1>
        <p className="text-2xl text-[#345247] font-cairo font-bold mb-8">
          الصفحة غير موجودة
        </p>
        <button
          onClick={() => navigate('/')}
          className="bg-gradient-to-r from-[#345247] to-[#2d453b] text-white font-cairo font-bold px-8 py-4 rounded-2xl hover:shadow-2xl transition-all duration-300"
        >
          العودة للرئيسية
        </button>
      </div>
    </div>
  );
};

// Main App Component
function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          {/* Public Routes */}
          <Route path="/" element={<HomePage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/send-reset-code" element={<SendResetCodePage />} />
          <Route path="/verify-reset-code" element={<VerifyResetCodePage />} />
          <Route path="/post/:id" element={<PostDetailPage />} />
          <Route path="/posts/:type" element={<PostsPage />} />
          <Route path="/about" element={<AboutUsPage />} />
          <Route path="/contact" element={<ContactUsPage />} />
          <Route path="/privacy" element={<PrivacyPolicyPage />} />
          <Route path="/terms" element={<TermsConditionsPage />} />

          {/* Protected Routes - Require Authentication */}
          <Route
            path="/add-post"
            element={
              <ProtectedRoute>
                <CreatePostPage />
              </ProtectedRoute>
            }
          />

          {/* 404 Not Found - Must be last */}
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </Router>
    </AuthProvider>
  );
}

export default App;