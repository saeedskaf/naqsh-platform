import React from 'react';
import { AlertCircle } from 'lucide-react';

const ErrorWidget = ({ onRetry }) => {
  return (
    <div className="flex flex-col items-center justify-center pt-24 pb-16">
      <AlertCircle className="text-primary w-10 h-10 mb-2.5" />
      <p className="text-xl font-cairo mb-2">حدث خطأ أثناء تحميل البيانات</p>
      <button
        onClick={onRetry}
        className="mt-2 px-8 py-3 bg-primary text-white font-cairo font-bold rounded-xl hover:bg-opacity-90 transition-all"
      >
        إعادة المحاولة
      </button>
    </div>
  );
};

export default ErrorWidget;
