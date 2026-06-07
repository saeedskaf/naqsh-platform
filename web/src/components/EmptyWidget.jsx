import React from 'react';
import { Inbox } from 'lucide-react';

const EmptyWidget = ({ message = 'لا توجد منشورات' }) => {
  return (
    <div className="flex flex-col items-center justify-center py-16">
      <Inbox className="text-primary w-10 h-10 mb-2.5" />
      <p className="text-xl font-cairo">{message}</p>
    </div>
  );
};

export default EmptyWidget;
