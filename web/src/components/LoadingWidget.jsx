import React from 'react';

const LoadingWidget = () => {
  const LoadingBar = () => (
    <div className="h-3.5 bg-gray-300 rounded-md"></div>
  );

  const LoadingCard = () => (
    <div className="bg-white rounded-2xl p-2.5 mb-3">
      <div className="flex items-start">
        <div className="w-28 h-24 bg-gray-300 rounded-xl flex-shrink-0"></div>
        <div className="flex-1 mr-3 space-y-2 mt-0.5">
          <LoadingBar />
          <LoadingBar />
          <div className="h-3.5">
            <LoadingBar />
          </div>
        </div>
      </div>
    </div>
  );

  return (
    <div className="px-3 pt-2 pb-4">
      {[1, 2, 3, 4, 5, 6].map((i) => (
        <LoadingCard key={i} />
      ))}
    </div>
  );
};

export const LoadingSpinner = ({ size = 'md' }) => {
  const sizeClasses = {
    sm: 'w-5 h-5 border-2',
    md: 'w-8 h-8 border-3',
    lg: 'w-12 h-12 border-4',
  };

  return (
    <div className="flex justify-center items-center p-4">
      <div
        className={`${sizeClasses[size]} border-primary border-t-transparent rounded-full animate-spin`}
      ></div>
    </div>
  );
};

export default LoadingWidget;
