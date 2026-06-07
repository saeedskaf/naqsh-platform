import React, { useState } from 'react';
import { X, ChevronLeft, ChevronRight } from 'lucide-react';
import { LoadingSpinner } from './LoadingWidget';

const ImageViewer = ({ images, initialIndex = 0, onClose }) => {
  const [currentIndex, setCurrentIndex] = useState(initialIndex);
  const [imageLoaded, setImageLoaded] = useState(false);
  const [scale, setScale] = useState(1);

  const handlePrevious = () => {
    setImageLoaded(false);
    setScale(1);
    setCurrentIndex((prev) => (prev === 0 ? images.length - 1 : prev - 1));
  };

  const handleNext = () => {
    setImageLoaded(false);
    setScale(1);
    setCurrentIndex((prev) => (prev === images.length - 1 ? 0 : prev + 1));
  };

  const handleZoom = () => {
    setScale((prev) => (prev === 1 ? 2 : prev === 2 ? 4 : 1));
  };

  return (
    <div className="fixed inset-0 z-50 bg-black">
      {/* Header */}
      <div className="absolute top-0 left-0 right-0 bg-black/50 p-4 z-10">
        <div className="flex items-center justify-between">
          <button
            onClick={onClose}
            className="text-white hover:bg-white/10 p-2 rounded-full transition-all"
          >
            <X size={28} />
          </button>
          <p className="text-white font-cairo font-semibold text-lg">
            {currentIndex + 1} / {images.length}
          </p>
          <div className="w-10"></div>
        </div>
      </div>

      {/* Image Container */}
      <div className="absolute inset-0 flex items-center justify-center">
        <button
          onClick={handleZoom}
          className="relative"
          style={{
            transform: `scale(${scale})`,
            transition: 'transform 0.3s ease',
          }}
        >
          {!imageLoaded && (
            <div className="absolute inset-0 flex items-center justify-center">
              <LoadingSpinner size="lg" />
            </div>
          )}
          <img
            src={images[currentIndex]}
            alt={`Image ${currentIndex + 1}`}
            className="max-w-full max-h-screen object-contain"
            onLoad={() => setImageLoaded(true)}
            onError={(e) => {
              e.target.src = '/logo.png';
            }}
          />
        </button>
      </div>

      {/* Navigation Buttons */}
      {images.length > 1 && (
        <>
          <button
            onClick={handlePrevious}
            className="absolute right-4 top-1/2 -translate-y-1/2 bg-black/50 text-white p-3 rounded-full hover:bg-black/70 transition-all z-10"
          >
            <ChevronRight size={32} />
          </button>
          <button
            onClick={handleNext}
            className="absolute left-4 top-1/2 -translate-y-1/2 bg-black/50 text-white p-3 rounded-full hover:bg-black/70 transition-all z-10"
          >
            <ChevronLeft size={32} />
          </button>
        </>
      )}

      {/* Page Indicators */}
      {images.length > 1 && (
        <div className="absolute bottom-8 left-1/2 -translate-x-1/2 bg-black/60 px-4 py-2 rounded-full flex items-center gap-2">
          {images.map((_, index) => (
            <button
              key={index}
              onClick={() => {
                setImageLoaded(false);
                setScale(1);
                setCurrentIndex(index);
              }}
              className={`w-2 h-2 rounded-full transition-all ${
                index === currentIndex ? 'bg-white w-6' : 'bg-white/40'
              }`}
            />
          ))}
        </div>
      )}
    </div>
  );
};

export default ImageViewer;
