import React, { useState, useEffect } from 'react';
import { X, Loader2 } from 'lucide-react';
import api from '../services/api';

const partnersService = {
    getPartners: async () => {
        try {
            const response = await api.get('/core/partners/');

            const partnersData = Array.isArray(response.data)
                ? response.data.map((partner) => ({
                    id: partner.id,
                    name: partner.name,
                    logo: partner.logo_url,
                }))
                : [];

            console.log('Partners data from service:', partnersData);

            return partnersData;
        } catch (error) {
            console.error('Error fetching partners:', error);
            return [];
        }
    },
};

const PartnersModal = ({ isOpen, onClose }) => {
    const [partners, setPartners] = useState([]);
    const [loading, setLoading] = useState(false);

    useEffect(() => {
        if (isOpen) {
            fetchPartners();
        }
    }, [isOpen]);

    const fetchPartners = async () => {
        setLoading(true);
        try {
            const data = await partnersService.getPartners();
            console.log('Partners in component:', data);
            setPartners(Array.isArray(data) ? data : []);
        } catch (error) {
            console.error('Failed to load partners in component:', error);
            setPartners([]);
        } finally {
            setLoading(false);
        }
    };

    if (!isOpen) return null;

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
            <div
                className="absolute inset-0 bg-black/60 backdrop-blur-sm"
                onClick={onClose}
            />

            <div className="relative bg-white rounded-3xl shadow-2xl max-w-4xl w-full max-h-[90vh] overflow-hidden">
                <div className="sticky top-0 bg-gradient-to-r from-[#345247] to-[#2d453b] px-8 py-6 flex items-center justify-between">
                    <h2 className="text-white font-bold text-2xl sm:text-3xl">
                        شركاؤنا
                    </h2>
                    <button
                        onClick={onClose}
                        className="p-2 rounded-full bg-white/20 hover:bg:white/30 text-white transition-all duration-300 hover:scale-110 active:scale-95"
                        aria-label="Close"
                    >
                        <X size={24} />
                    </button>
                </div>

                <div className="p-8 overflow-y-auto max-h-[calc(90vh-100px)]">
                    {loading ? (
                        <div className="flex flex-col items-center justify-center py-20 gap-4">
                            <Loader2 className="w-12 h-12 text-[#345247] animate-spin" />
                            <p className="text-[#345247]/60 text-lg">جاري التحميل...</p>
                        </div>
                    ) : partners.length === 0 ? (
                        <div className="text-center py-20">
                            <p className="text-[#345247]/60 text-xl">
                                لا توجد شراكات حالياً
                            </p>
                        </div>
                    ) : (
                        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
                            {partners.map((partner) => (
                                <div
                                    key={partner.id}
                                    className="group relative bg-gradient-to-br from-slate-50 to-white rounded-2xl p-6 shadow-lg hover:shadow-xl border border-slate-100 transition-all duration-300 hover:scale-105"
                                >
                                    <div className="aspect-square bg-white rounded-xl overflow-hidden mb-4 flex items-center justify-center p-4">
                                        <img
                                            src={partner.logo}
                                            alt={partner.name}
                                            className="max-w-full max-h-full object-contain"
                                            onError={(e) => {
                                                e.target.style.display = 'none';
                                                if (e.target.nextElementSibling) {
                                                    e.target.nextElementSibling.style.display = 'flex';
                                                }
                                            }}
                                        />
                                        <div className="hidden w-full h-full items-center justify-center bg-gradient-to-br from-[#345247]/10 to-[#A3C1A8]/10 rounded-xl">
                                            <span className="text-[#345247] font-bold text-4xl">
                                                {(partner.name && partner.name.charAt(0)) || '?'}
                                            </span>
                                        </div>
                                    </div>
                                    <h3 className="text-[#345247] font-bold text-xl text-center">
                                        {partner.name}
                                    </h3>
                                </div>
                            ))}
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
};

export default PartnersModal;