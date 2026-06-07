import React, { useState, useCallback, useEffect, useRef, memo } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { postsService } from '../services/postsService';
import {
    ArrowRight,
    X,
    Upload,
    Loader,
    Send,
    AlertCircle,
    FileText,
    MapPin,
    Tag,
    Calendar,
    CheckCircle
} from 'lucide-react';

// Constants
const CATEGORIES = [
    { value: 'activities', label: 'فعاليات وأنشطة', color: 'from-amber-500 to-amber-700' },
    { value: 'volunteer', label: 'تطوع', color: 'from-emerald-500 to-emerald-700' },
];

const MAX_IMAGES = 5;
const VALID_IMAGE_TYPES = ['image/jpeg', 'image/jpg', 'image/png', 'image/webp'];
const MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
const SUCCESS_MESSAGE_DURATION = 5000;
const TODAY = new Date().toISOString().split('T')[0];

const INITIAL_FORM_STATE = {
    title: '',
    shortDescription: '',
    content: '',
    category: 'activities',
    address: '',
    eventDate: '',
    images: []
};

// Utility function for class names
const cn = (...classes) => classes.filter(Boolean).join(' ');

// Form Field Component
const FormField = memo(({ label, error, required = false, children, hint }) => (
    <div className="space-y-2">
        <label className="block text-[#345247] font-cairo font-bold text-base">
            {label} {required && <span className="text-red-500" aria-label="required">*</span>}
        </label>
        {hint && (
            <p className="text-[#345247]/60 font-cairo text-sm mb-2">{hint}</p>
        )}
        {children}
        {error && (
            <div className="flex items-center gap-2 text-red-500 font-cairo text-sm" role="alert">
                <AlertCircle className="w-4 h-4 flex-shrink-0" />
                <span>{error}</span>
            </div>
        )}
    </div>
));

FormField.displayName = 'FormField';

// Image Preview Component
const ImagePreview = memo(({ src, index, onRemove, disabled }) => (
    <div className="relative group">
        <img
            src={src}
            alt={`معاينة ${index + 1}`}
            className="w-full h-40 object-cover rounded-2xl border-2 border-slate-200 bg-slate-50"
            loading="lazy"
        />
        <button
            type="button"
            onClick={() => onRemove(index)}
            disabled={disabled}
            className={cn(
                "absolute top-2 right-2 bg-red-500 text-white p-2 rounded-full",
                "opacity-0 group-hover:opacity-100 transition-all duration-300",
                "hover:bg-red-600 hover:scale-110 focus:opacity-100 focus:outline-none focus:ring-2 focus:ring-red-500 focus:ring-offset-2",
                disabled && "cursor-not-allowed opacity-50"
            )}
            aria-label={`حذف الصورة ${index + 1}`}
        >
            <X className="w-4 h-4" />
        </button>
    </div>
));

ImagePreview.displayName = 'ImagePreview';

// Category Button Component
const CategoryButton = memo(({ category, isSelected, onClick }) => (
    <button
        type="button"
        onClick={onClick}
        className={cn(
            "relative p-4 rounded-2xl border-2 transition-all duration-300",
            "focus:outline-none focus:ring-4 focus:ring-[#345247]/20",
            isSelected
                ? 'border-[#345247] bg-[#34524710] shadow-md'
                : 'border-slate-200 hover:border-slate-300 hover:shadow-sm'
        )}
        aria-pressed={isSelected}
    >
        <div className={cn(
            "w-8 h-8 mx-auto mb-2 rounded-xl flex items-center justify-center",
            `bg-gradient-to-br ${category.color}`
        )}>
            <Tag className="w-4 h-4 text-white" />
        </div>
        <p className="text-[#345247] font-cairo font-bold text-sm text-center">
            {category.label}
        </p>
    </button>
));

CategoryButton.displayName = 'CategoryButton';

// Alert Component
const Alert = memo(({ type = 'success', message, onClose }) => {
    const styles = {
        success: {
            bg: 'bg-emerald-50',
            border: 'border-emerald-200',
            text: 'text-emerald-700',
            icon: CheckCircle
        },
        error: {
            bg: 'bg-red-50',
            border: 'border-red-200',
            text: 'text-red-700',
            icon: AlertCircle
        }
    };

    const style = styles[type];
    const Icon = style.icon;

    return (
        <div
            className={cn(
                style.bg,
                style.border,
                "border rounded-2xl p-4 flex items-start gap-3 animate-in fade-in slide-in-from-top-2"
            )}
            role="alert"
        >
            <Icon className={cn(style.text, "w-5 h-5 flex-shrink-0 mt-0.5")} />
            <p className={cn(style.text, "font-cairo font-bold text-sm flex-1")}>{message}</p>
            {onClose && (
                <button
                    onClick={onClose}
                    className={cn(style.text, "hover:opacity-70 transition-opacity")}
                    aria-label="إغلاق"
                >
                    <X className="w-4 h-4" />
                </button>
            )}
        </div>
    );
});

Alert.displayName = 'Alert';

// Main Component
const CreatePostPage = () => {
    const navigate = useNavigate();
    const { user } = useAuth();
    const fileInputRef = useRef(null);

    const [formData, setFormData] = useState(INITIAL_FORM_STATE);
    const [errors, setErrors] = useState({});
    const [isLoading, setIsLoading] = useState(false);
    const [previewImages, setPreviewImages] = useState([]);
    const [successMessage, setSuccessMessage] = useState('');

    // Cleanup preview URLs on unmount
    useEffect(() => {
        return () => {
            previewImages.forEach(url => {
                try {
                    URL.revokeObjectURL(url);
                } catch (error) {
                    console.warn('Failed to revoke object URL:', error);
                }
            });
        };
    }, [previewImages]);

    // Auto-hide success message
    useEffect(() => {
        if (successMessage) {
            const timer = setTimeout(() => {
                setSuccessMessage('');
            }, SUCCESS_MESSAGE_DURATION);
            return () => clearTimeout(timer);
        }
    }, [successMessage]);

    // Input change handler
    const handleChange = useCallback((e) => {
        const { name, value } = e.target;
        setFormData(prev => ({ ...prev, [name]: value }));

        // Clear error for the field being edited
        if (errors[name]) {
            setErrors(prev => {
                const newErrors = { ...prev };
                delete newErrors[name];
                return newErrors;
            });
        }
    }, [errors]);

    // Image validation
    const validateImages = useCallback((files) => {
        const errors = [];

        if (files.length + formData.images.length > MAX_IMAGES) {
            errors.push(`يمكنك إضافة ${MAX_IMAGES} صور كحد أقصى`);
            return errors;
        }

        const invalidTypes = files.filter(file => !VALID_IMAGE_TYPES.includes(file.type));
        if (invalidTypes.length > 0) {
            errors.push('يرجى اختيار صور بصيغة JPG, PNG, أو WEBP فقط');
        }

        const oversizedFiles = files.filter(file => file.size > MAX_FILE_SIZE);
        if (oversizedFiles.length > 0) {
            errors.push('حجم الصورة يجب أن لا يتجاوز 5 ميجابايت');
        }

        return errors;
    }, [formData.images.length]);

    // Image upload handler
    const handleImageUpload = useCallback((e) => {
        const files = Array.from(e.target.files);
        if (files.length === 0) return;

        const validationErrors = validateImages(files);
        if (validationErrors.length > 0) {
            setErrors(prev => ({ ...prev, images: validationErrors[0] }));
            return;
        }

        try {
            const newPreviews = files.map(file => URL.createObjectURL(file));
            setPreviewImages(prev => [...prev, ...newPreviews]);
            setFormData(prev => ({ ...prev, images: [...prev.images, ...files] }));
            setErrors(prev => {
                const newErrors = { ...prev };
                delete newErrors.images;
                return newErrors;
            });
        } catch (error) {
            console.error('Error creating preview:', error);
            setErrors(prev => ({ ...prev, images: 'فشل في معاينة الصور' }));
        }

        // Reset file input
        if (fileInputRef.current) {
            fileInputRef.current.value = '';
        }
    }, [formData.images.length, validateImages]);

    // Remove image handler
    const handleRemoveImage = useCallback((index) => {
        try {
            URL.revokeObjectURL(previewImages[index]);
        } catch (error) {
            console.warn('Failed to revoke URL:', error);
        }

        setPreviewImages(prev => prev.filter((_, i) => i !== index));
        setFormData(prev => ({ ...prev, images: prev.images.filter((_, i) => i !== index) }));
    }, [previewImages]);

    // Form validation
    const validateForm = useCallback(() => {
        const newErrors = {};

        const validations = [
            { key: 'title', message: 'العنوان مطلوب', minLength: 3 },
            { key: 'shortDescription', message: 'الوصف المختصر مطلوب', minLength: 10 },
            { key: 'content', message: 'المحتوى مطلوب', minLength: 20 },
            { key: 'address', message: 'الموقع مطلوب', minLength: 3 },
            { key: 'eventDate', message: 'تاريخ الفعالية مطلوب' },
            { key: 'category', message: 'الفئة مطلوبة' }
        ];

        validations.forEach(({ key, message, minLength }) => {
            const value = formData[key];
            if (!value || (typeof value === 'string' && !value.trim())) {
                newErrors[key] = message;
            } else if (minLength && value.trim().length < minLength) {
                newErrors[key] = `${message.split(' ')[0]} يجب أن يحتوي على ${minLength} أحرف على الأقل`;
            }
        });

        if (formData.images.length === 0) {
            newErrors.images = 'يرجى اختيار صورة واحدة على الأقل';
        }

        // Validate event date is in the future
        if (formData.eventDate && formData.eventDate < TODAY) {
            newErrors.eventDate = 'تاريخ الفعالية يجب أن يكون في المستقبل';
        }

        setErrors(newErrors);
        return Object.keys(newErrors).length === 0;
    }, [formData]);

    // Reset form handler
    const resetForm = useCallback(() => {
        // Cleanup preview URLs
        previewImages.forEach(url => {
            try {
                URL.revokeObjectURL(url);
            } catch (error) {
                console.warn('Failed to revoke URL:', error);
            }
        });

        setFormData(INITIAL_FORM_STATE);
        setPreviewImages([]);
        setErrors({});

        // Reset file input
        if (fileInputRef.current) {
            fileInputRef.current.value = '';
        }
    }, [previewImages]);

    // Form submit handler
    const handleSubmit = async (e) => {
        e.preventDefault();
        e.stopPropagation();

        if (!validateForm()) {
            window.scrollTo({ top: 0, behavior: 'smooth' });
            return;
        }

        setIsLoading(true);
        setErrors({});
        setSuccessMessage('');

        try {
            const result = await postsService.addPost({
                title: formData.title.trim(),
                shortDescription: formData.shortDescription.trim(),
                content: formData.content.trim(),
                address: formData.address.trim(),
                eventDate: formData.eventDate,
                category: formData.category,
                images: formData.images,
            });

            console.log('Post submitted successfully:', result);

            // Reset form
            resetForm();

            // Show success message
            setSuccessMessage('تم إرسال المنشور إلى إدارة التطبيق بنجاح! يمكنك إضافة منشور آخر.');

            // Scroll to top
            window.scrollTo({ top: 0, behavior: 'smooth' });
        } catch (error) {
            console.error('Error submitting post:', error);
            setErrors({
                general: error.message || 'فشل إضافة المنشور. يرجى المحاولة مرة أخرى.'
            });
            window.scrollTo({ top: 0, behavior: 'smooth' });
        } finally {
            setIsLoading(false);
        }
    };

    // Input class name generator
    const getInputClassName = useCallback((hasError) => cn(
        "w-full px-4 py-4 bg-slate-50 border-2 rounded-2xl",
        "font-cairo text-[#345247] placeholder:text-[#345247]/30",
        "transition-all duration-300 focus:outline-none focus:ring-4",
        hasError
            ? 'border-red-300 focus:border-red-400 focus:ring-red-100'
            : 'border-slate-200 focus:border-[#345247] focus:ring-[#345247]/10'
    ), []);

    return (
        <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-50">
            {/* Header */}
            <header className="fixed top-0 left-0 right-0 z-50 bg-white/80 backdrop-blur-2xl shadow-lg shadow-black/5">
                <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
                    <div className="flex items-center justify-between h-20">

                        <button
                            onClick={() => navigate('/')}
                            className="absolute left-1/2 transform -translate-x-1/2 hover:scale-105 transition-all duration-300 focus:outline-none focus:ring-2 focus:ring-[#345247]/20 rounded-lg"
                            aria-label="الصفحة الرئيسية"
                        >
                            <img
                                src="/icon.png"
                                alt="Naqsh Logo"
                                className="h-16 sm:h-20 w-auto drop-shadow-lg"
                            />
                        </button>

                        <div className="w-20" aria-hidden="true" />
                    </div>
                </div>
            </header>

            {/* Main Content */}
            <main className="pt-32 pb-16">
                <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
                    {/* Page Header */}
                    <div className="text-center mb-8">
                        <div className="inline-flex items-center gap-2 bg-gradient-to-r from-[#345247]/10 via-[#A3C1A8]/10 to-[#345247]/10 backdrop-blur-sm rounded-full px-6 py-3 border border-[#345247]/20 shadow-lg mb-6">
                            <FileText className="w-5 h-5 text-[#A3C1A8]" />
                            <span className="text-[#345247] font-cairo font-bold text-sm">إضافة منشور</span>
                        </div>

                        <h1 className="text-4xl sm:text-5xl font-cairo font-black text-[#345247] mb-4">
                            منشور جديد
                        </h1>
                        <p className="text-lg text-[#345247]/70 font-cairo">
                            شارك محتواك مع المجتمع
                        </p>
                    </div>

                    {/* Form Card */}
                    <div className="bg-white rounded-3xl shadow-xl shadow-black/5 p-8 sm:p-10 border border-slate-100">
                        <form onSubmit={handleSubmit} className="space-y-6" noValidate>
                            {/* Success Message */}
                            {successMessage && (
                                <Alert
                                    type="success"
                                    message={successMessage}
                                    onClose={() => setSuccessMessage('')}
                                />
                            )}

                            {/* General Error */}
                            {errors.general && (
                                <Alert
                                    type="error"
                                    message={errors.general}
                                    onClose={() => setErrors(prev => {
                                        const newErrors = { ...prev };
                                        delete newErrors.general;
                                        return newErrors;
                                    })}
                                />
                            )}

                            {/* Title */}
                            <FormField label="العنوان" error={errors.title} required>
                                <input
                                    type="text"
                                    id="title"
                                    name="title"
                                    className={getInputClassName(errors.title)}
                                    placeholder="أدخل عنوان المنشور"
                                    value={formData.title}
                                    onChange={handleChange}
                                    disabled={isLoading}
                                    maxLength={100}
                                    aria-required="true"
                                    aria-invalid={!!errors.title}
                                    aria-describedby={errors.title ? 'title-error' : undefined}
                                />
                            </FormField>

                            {/* Short Description */}
                            <FormField
                                label="الوصف المختصر"
                                error={errors.shortDescription}
                                required
                                hint="وصف قصير يظهر في قائمة المنشورات"
                            >
                                <textarea
                                    id="shortDescription"
                                    name="shortDescription"
                                    rows={2}
                                    className={cn(getInputClassName(errors.shortDescription), "resize-none")}
                                    placeholder="وصف قصير للمنشور"
                                    value={formData.shortDescription}
                                    onChange={handleChange}
                                    disabled={isLoading}
                                    maxLength={200}
                                    aria-required="true"
                                    aria-invalid={!!errors.shortDescription}
                                />
                            </FormField>

                            {/* Content */}
                            <FormField label="المحتوى التفصيلي" error={errors.content} required>
                                <textarea
                                    id="content"
                                    name="content"
                                    rows={6}
                                    className={cn(getInputClassName(errors.content), "resize-none")}
                                    placeholder="أدخل المحتوى الكامل للمنشور"
                                    value={formData.content}
                                    onChange={handleChange}
                                    disabled={isLoading}
                                    maxLength={2000}
                                    aria-required="true"
                                    aria-invalid={!!errors.content}
                                />
                            </FormField>

                            {/* Address */}
                            <FormField label="الموقع" error={errors.address} required>
                                <div className="relative">
                                    <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                                        <MapPin className="text-[#345247]/40 w-5 h-5" />
                                    </div>
                                    <input
                                        type="text"
                                        id="address"
                                        name="address"
                                        className={cn(getInputClassName(errors.address), "pr-12")}
                                        placeholder="أدخل الموقع"
                                        value={formData.address}
                                        onChange={handleChange}
                                        disabled={isLoading}
                                        maxLength={150}
                                        aria-required="true"
                                        aria-invalid={!!errors.address}
                                    />
                                </div>
                            </FormField>

                            {/* Event Date */}
                            <FormField label="تاريخ الفعالية" error={errors.eventDate} required>
                                <div className="relative">
                                    <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                                        <Calendar className="text-[#345247]/40 w-5 h-5" />
                                    </div>
                                    <input
                                        type="date"
                                        id="eventDate"
                                        name="eventDate"
                                        min={TODAY}
                                        className={cn(getInputClassName(errors.eventDate), "pr-12")}
                                        value={formData.eventDate}
                                        onChange={handleChange}
                                        disabled={isLoading}
                                        aria-required="true"
                                        aria-invalid={!!errors.eventDate}
                                    />
                                </div>
                            </FormField>

                            {/* Category Selection */}
                            <FormField label="الفئة" error={errors.category} required>
                                <div className="grid grid-cols-2 gap-3" role="group" aria-label="اختر فئة">
                                    {CATEGORIES.map((category) => (
                                        <CategoryButton
                                            key={category.value}
                                            category={category}
                                            isSelected={formData.category === category.value}
                                            onClick={() => {
                                                setFormData(prev => ({ ...prev, category: category.value }));
                                                if (errors.category) {
                                                    setErrors(prev => {
                                                        const newErrors = { ...prev };
                                                        delete newErrors.category;
                                                        return newErrors;
                                                    });
                                                }
                                            }}
                                        />
                                    ))}
                                </div>
                            </FormField>

                            {/* Image Upload */}
                            <FormField
                                label={`الصور (صورة واحدة على الأقل - حتى ${MAX_IMAGES} صور)`}
                                error={errors.images}
                                required
                            >
                                <label
                                    className={cn(
                                        "relative block w-full",
                                        (isLoading || formData.images.length >= MAX_IMAGES)
                                            ? 'cursor-not-allowed opacity-50'
                                            : 'cursor-pointer'
                                    )}
                                >
                                    <input
                                        ref={fileInputRef}
                                        type="file"
                                        accept={VALID_IMAGE_TYPES.join(',')}
                                        multiple
                                        onChange={handleImageUpload}
                                        className="sr-only"
                                        disabled={isLoading || formData.images.length >= MAX_IMAGES}
                                        aria-label="اختر صور"
                                    />
                                    <div className={cn(
                                        "border-2 border-dashed rounded-2xl p-8 text-center transition-all duration-300",
                                        errors.images ? "border-red-300" : "border-slate-300 hover:border-[#345247]"
                                    )}>
                                        <Upload className="w-12 h-12 text-[#345247]/40 mx-auto mb-3" />
                                        <p className="text-[#345247] font-cairo font-bold text-base mb-1">
                                            اضغط لاختيار الصور
                                        </p>
                                        <p className="text-[#345247]/60 font-cairo text-sm">
                                            PNG, JPG, WEBP - حتى {MAX_IMAGES} صور (5MB لكل صورة)
                                        </p>
                                        {formData.images.length > 0 && (
                                            <p className="text-[#345247] font-cairo text-sm mt-2 font-bold">
                                                {formData.images.length} من {MAX_IMAGES} صورة مختارة
                                            </p>
                                        )}
                                    </div>
                                </label>

                                {previewImages.length > 0 && (
                                    <div className="grid grid-cols-2 sm:grid-cols-3 gap-4 mt-4">
                                        {previewImages.map((preview, index) => (
                                            <ImagePreview
                                                key={`${preview}-${index}`}
                                                src={preview}
                                                index={index}
                                                onRemove={handleRemoveImage}
                                                disabled={isLoading}
                                            />
                                        ))}
                                    </div>
                                )}
                            </FormField>

                            {/* Submit Button */}
                            <button
                                type="submit"
                                disabled={isLoading}
                                className={cn(
                                    "group relative w-full bg-gradient-to-r from-[#345247] to-[#2d453b]",
                                    "text-white font-cairo font-black py-5 rounded-2xl text-lg",
                                    "transition-all duration-300 overflow-hidden",
                                    "focus:outline-none focus:ring-4 focus:ring-[#345247]/30",
                                    isLoading
                                        ? "opacity-50 cursor-not-allowed"
                                        : "hover:shadow-2xl hover:scale-105 active:scale-100"
                                )}
                                aria-busy={isLoading}
                            >
                                {isLoading ? (
                                    <span className="flex items-center justify-center gap-3">
                                        <Loader className="w-5 h-5 animate-spin" />
                                        جاري الإرسال...
                                    </span>
                                ) : (
                                    <span className="flex items-center justify-center gap-3">
                                        إرسال المنشور
                                        <Send className="w-5 h-5 group-hover:-translate-x-1 transition-transform" />
                                    </span>
                                )}
                            </button>
                        </form>
                    </div>
                </div>
            </main>
        </div>
    );
};

export default CreatePostPage;