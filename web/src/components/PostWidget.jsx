import React from 'react';
import { useNavigate } from 'react-router-dom';
import { Clock } from 'lucide-react';
import { formatDate } from '../utils/dateFormatter';

const PostWidget = ({ post }) => {
  const navigate = useNavigate();

  const handleClick = () => {
    navigate(`/post/${post.id}`, { state: { post } });
  };

  const imageUrl = post.images && post.images.length > 0 
    ? (post.images[0].imageUrl || post.images[0].image_url) 
    : null;

  return (
    <button
      onClick={handleClick}
      className="w-full bg-secondary rounded-2xl border border-primary/40 shadow-lg hover:shadow-xl transition-all p-2.5 text-right"
    >
      <div className="flex items-start">
        {/* Image Thumbnail */}
        <div className="w-28 h-24 rounded-xl overflow-hidden flex-shrink-0 bg-secondary">
          {imageUrl ? (
            <img
              src={imageUrl}
              alt={post.title}
              className="w-full h-full object-cover"
              onError={(e) => {
                e.target.src = '/logo.png';
                e.target.style.objectFit = 'contain';
              }}
            />
          ) : (
            <div className="w-full h-full flex items-center justify-center">
              <img
                src="/logo.png"
                alt="Naqsh Logo"
                className="w-20 h-20 object-contain"
              />
            </div>
          )}
        </div>

        {/* Content */}
        <div className="flex-1 mr-3 text-right">
          <h3 className="text-primary font-cairo font-semibold line-clamp-1 text-right">
            {post.title}
          </h3>
          <p className="text-gray-700 font-cairo text-sm mt-1.5 line-clamp-2 text-right">
            {post.shortDescription || post.short_description}
          </p>
          <div className="flex items-center justify-start mt-2.5">
            <Clock className="text-primary w-3.5 h-3.5 ml-1.5" />
            <span className="text-primary font-cairo font-bold text-sm">
              {formatDate(post.createdAt || post.created_at)}
            </span>
          </div>
        </div>
      </div>
    </button>
  );
};

export default PostWidget;
