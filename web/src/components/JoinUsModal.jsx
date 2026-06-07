import React, { useState } from 'react';
import { X, User, Phone, Mail, MapPin, Calendar, Globe, FileText, Loader, CheckCircle, AlertCircle } from 'lucide-react';
import { userService } from '../services/userService';

const JoinUsModal = ({ isOpen, onClose }) => {
    const [formData, setFormData] = useState({
        fullName: '',
        phone: '',
        email: '',
        city: '',
        birthdate: '',
        nationality: '',
        bio: ''
    });
    const [isLoading, setIsLoading] = useState(false);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState(false);

    const handleChange = (e) => {
        const { name, value } = e.target;
        setFormData(prev => ({
            ...prev,
            [name]: value
        }));
        if (error) setError('');
    };

    const validateForm = () => {
        if (!formData.fullName.trim()) {
            setError('الاسم الكامل مطلوب');
            return false;
        }
        if (!formData.phone.trim()) {
            setError('رقم الجوال مطلوب');
            return false;
        }
        if (!/^05\d{8}$/.test(formData.phone)) {
            setError('رقم الجوال يجب أن يبدأ بـ 05 ويتكون من 10 أرقام');
            return false;
        }
        if (!formData.email.trim()) {
            setError('البريد الإلكتروني مطلوب');
            return false;
        }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email)) {
            setError('البريد الإلكتروني غير صحيح');
            return false;
        }
        if (!formData.city.trim()) {
            setError('المدينة مطلوبة');
            return false;
        }
        if (!formData.birthdate) {
            setError('تاريخ الميلاد مطلوب');
            return false;
        }
        if (!formData.nationality.trim()) {
            setError('الجنسية مطلوبة');
            return false;
        }
        return true;
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        setError('');

        if (!validateForm()) {
            return;
        }

        setIsLoading(true);

        try {
            await userService.joinUs(
                formData.fullName,
                formData.phone,
                formData.email,
                formData.city,
                formData.birthdate,
                formData.nationality,
                formData.bio || null
            );

            setSuccess(true);

            setTimeout(() => {
                onClose();
                setFormData({
                    fullName: '',
                    phone: '',
                    email: '',
                    city: '',
                    birthdate: '',
                    nationality: '',
                    bio: ''
                });
                setSuccess(false);
                setError('');
            }, 2000);
        } catch (err) {
            setError(err.message || 'حدث خطأ أثناء إرسال البيانات');
        } finally {
            setIsLoading(false);
        }
    };

    const handleClose = () => {
        if (!isLoading) {
            onClose();
            setTimeout(() => {
                setFormData({
                    fullName: '',
                    phone: '',
                    email: '',
                    city: '',
                    birthdate: '',
                    nationality: '',
                    bio: ''
                });
                setError('');
                setSuccess(false);
            }, 300);
        }
    };

    if (!isOpen) return null;

    return (
        <div
            className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-sm animate-in fade-in duration-200"
            onClick={handleClose}
        >
            <div
                className="bg-white rounded-lg shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto animate-in zoom-in-95 duration-300 scrollbar-thin scrollbar-track-gray-100 scrollbar-thumb-[#345247]"
                dir="rtl"
                onClick={(e) => e.stopPropagation()}
            >
                {/* Header */}
                <div className="sticky top-0 bg-white border-b border-gray-100 px-6 py-5 rounded-t-lg z-10">
                    <div className="flex items-center justify-between">
                        <div>
                            <h2 className="text-2xl font-cairo font-black text-[#345247]">
                                انضم إلى نقش الابتكار
                            </h2>
                            <p className="text-sm text-[#345247]/60 font-cairo mt-1">
                                املأ البيانات التالية للانضمام إلى مجتمعنا
                            </p>
                        </div>
                        <button
                            onClick={handleClose}
                            disabled={isLoading}
                            className="text-gray-400 hover:text-gray-600 p-2 rounded-lg hover:bg-gray-100 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                            aria-label="إغلاق"
                        >
                            <X size={24} />
                        </button>
                    </div>
                </div>

                {/* Success Message */}
                {success && (
                    <div className="mx-6 mt-6 bg-green-50 border border-green-200 rounded-lg p-4 flex items-center gap-3">
                        <CheckCircle className="text-green-600 w-5 h-5 flex-shrink-0" />
                        <p className="text-green-800 font-cairo font-bold">
                            شكراً لانضمامك إلينا! سوف يتم التواصل معك قريباً
                        </p>
                    </div>
                )}

                {/* Error Message */}
                {error && (
                    <div className="mx-6 mt-6 bg-red-50 border border-red-200 rounded-lg p-4 flex items-center gap-3">
                        <AlertCircle className="text-red-600 w-5 h-5 flex-shrink-0" />
                        <p className="text-red-800 font-cairo font-semibold">
                            {error}
                        </p>
                    </div>
                )}

                {/* Form */}
                <form onSubmit={handleSubmit} className="p-6 space-y-5">
                    {/* Full Name */}
                    <div>
                        <label htmlFor="fullName" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            الاسم الكامل <span className="text-red-500">*</span>
                        </label>
                        <div className="relative">
                            <User className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <input
                                id="fullName"
                                type="text"
                                name="fullName"
                                value={formData.fullName}
                                onChange={handleChange}
                                placeholder="أدخل اسمك الكامل"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all"
                                disabled={isLoading || success}
                            />
                        </div>
                    </div>

                    {/* Phone */}
                    <div>
                        <label htmlFor="phone" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            رقم الجوال (واتساب) <span className="text-red-500">*</span>
                        </label>
                        <div className="relative">
                            <Phone className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <input
                                id="phone"
                                type="tel"
                                name="phone"
                                value={formData.phone}
                                onChange={handleChange}
                                placeholder="05XXXXXXXX"
                                maxLength="10"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all"
                                disabled={isLoading || success}
                                dir="ltr"
                            />
                        </div>
                    </div>

                    {/* Email */}
                    <div>
                        <label htmlFor="email" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            البريد الإلكتروني <span className="text-red-500">*</span>
                        </label>
                        <div className="relative">
                            <Mail className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <input
                                id="email"
                                type="email"
                                name="email"
                                value={formData.email}
                                onChange={handleChange}
                                placeholder="example@mail.com"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all"
                                disabled={isLoading || success}
                                dir="ltr"
                            />
                        </div>
                    </div>

                    {/* City */}
                    <div>
                        <label htmlFor="city" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            المدينة <span className="text-red-500">*</span>
                        </label>
                        <div className="relative">
                            <MapPin className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <input
                                id="city"
                                type="text"
                                name="city"
                                value={formData.city}
                                onChange={handleChange}
                                placeholder="أدخل اسم مدينتك"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all"
                                disabled={isLoading || success}
                            />
                        </div>
                    </div>

                    {/* Birthdate */}
                    <div>
                        <label
                            htmlFor="birthdate"
                            className="block text-[#345247] font-cairo font-bold text-sm mb-2"
                        >
                            تاريخ الميلاد <span className="text-red-500">*</span>
                        </label>

                        <div className="relative">
                            {/* Calendar Icon */}
                            <Calendar className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none z-10" />

                            {/* Date Input */}
                            <input
                                id="birthdate"
                                type="date"
                                name="birthdate"
                                value={formData.birthdate}
                                onChange={handleChange}
                                max={new Date().toISOString().split('T')[0]}
                                className="w-full pr-12 pl-4 h-[52px] bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo text-sm focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all appearance-none text-center [&::-webkit-calendar-picker-indicator]:opacity-100 [&::-webkit-calendar-picker-indicator]:cursor-pointer [&::-webkit-calendar-picker-indicator]:absolute [&::-webkit-calendar-picker-indicator]:left-4 [&::-webkit-calendar-picker-indicator]:w-5 [&::-webkit-calendar-picker-indicator]:h-5"
                                disabled={isLoading || success}
                                dir="ltr"
                                style={{ minWidth: '0' }}
                            />

                            {/* Custom Placeholder */}
                            {!formData.birthdate && (
                                <span className="pointer-events-none absolute right-12 top-1/2 -translate-y-1/2 text-gray-400 text-sm font-cairo">
                                    اختر تاريخ ميلادك
                                </span>
                            )}
                        </div>
                    </div>

                    {/* Nationality */}
                    <div>
                        <label htmlFor="nationality" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            الجنسية <span className="text-red-500">*</span>
                        </label>
                        <div className="relative">
                            <Globe className="absolute right-4 top-1/2 -translate-y-1/2 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <input
                                id="nationality"
                                type="text"
                                name="nationality"
                                value={formData.nationality}
                                onChange={handleChange}
                                placeholder="أدخل جنسيتك"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all"
                                disabled={isLoading || success}
                            />
                        </div>
                    </div>

                    {/* Bio */}
                    <div>
                        <label htmlFor="bio" className="block text-[#345247] font-cairo font-bold text-sm mb-2">
                            نبذة عني (اختياري)
                        </label>
                        <div className="relative">
                            <FileText className="absolute right-4 top-4 text-[#345247]/40 w-5 h-5 pointer-events-none" />
                            <textarea
                                id="bio"
                                name="bio"
                                value={formData.bio}
                                onChange={handleChange}
                                placeholder="أخبرنا عن نفسك..."
                                rows="3"
                                maxLength="500"
                                className="w-full pr-12 pl-4 py-3.5 bg-gray-50 border-2 border-gray-200 rounded-lg text-[#345247] font-cairo focus:outline-none focus:ring-2 focus:ring-[#A3C1A8] focus:border-[#A3C1A8] transition-all resize-none"
                                disabled={isLoading || success}
                            />
                        </div>
                        {formData.bio && (
                            <p className="text-xs text-[#345247]/50 font-cairo mt-1 text-left" dir="ltr">
                                {formData.bio.length}/500
                            </p>
                        )}
                    </div>

                    {/* Submit Button */}
                    <button
                        type="submit"
                        disabled={isLoading || success}
                        className="w-full bg-gradient-to-r from-[#345247] to-[#2d453b] text-white font-cairo font-bold py-4 rounded-lg hover:shadow-lg hover:scale-[1.02] transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:scale-100 flex items-center justify-center gap-2"
                    >
                        {isLoading ? (
                            <>
                                <Loader className="w-5 h-5 animate-spin" />
                                <span>جاري الإرسال...</span>
                            </>
                        ) : success ? (
                            <>
                                <CheckCircle className="w-5 h-5" />
                                <span>تم الإرسال بنجاح</span>
                            </>
                        ) : (
                            <span>انضم إلينا</span>
                        )}
                    </button>
                </form>
            </div>
        </div>
    );
};

export default JoinUsModal;