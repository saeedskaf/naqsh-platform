import React, { createContext, useState, useContext, useEffect } from 'react';
import { userService } from '../services/userService';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Check if user is logged in on mount
    const currentUser = userService.getCurrentUser();
    const loggedIn = userService.isLoggedIn();

    if (currentUser && loggedIn) {
      setUser(currentUser);
      setIsAuthenticated(true);
    }
    setLoading(false);
  }, []);

  const login = async (email, password) => {
    try {
      const response = await userService.login(email, password);
      setUser(response.user);
      setIsAuthenticated(true);
      return response;
    } catch (error) {
      // Error is already formatted from userService
      throw error;
    }
  };

  const logout = () => {
    userService.logout();
    setUser(null);
    setIsAuthenticated(false);
  };

  const sendResetCode = async (email) => {
    try {
      return await userService.sendResetCode(email);
    } catch (error) {
      throw error;
    }
  };

  const verifyResetCode = async (code, newPassword) => {
    try {
      return await userService.verifyResetCode(code, newPassword);
    } catch (error) {
      throw error;
    }
  };

  const joinUs = async (fullName, phone, email, city, birthdate, nationality, bio) => {
    try {
      return await userService.joinUs(fullName, phone, email, city, birthdate, nationality, bio);
    } catch (error) {
      throw error;
    }
  };

  const value = {
    user,
    isAuthenticated,
    loading,
    login,
    logout,
    sendResetCode,
    verifyResetCode,
    joinUs,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};