import 'dart:io';
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHandler {
  static String getFriendlyMessage(Object error) {
    String formatted = error.toString();

    // Dio / Network Errors
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'No internet connection. Please check your network.';
      }
      if (error.error is SocketException) {
        return 'No internet connection. Please check your network.';
      }
      // Specific checks
      if (formatted.contains('host lookup') ||
          formatted.contains('SocketException')) {
        return 'No internet connection. Please check your network.';
      }
      if (error.response?.statusCode != null) {
        return 'Server error (${error.response?.statusCode}). Please try again.';
      }
    }

    // Network / Socket (General)
    if (error is SocketException ||
        formatted.contains('SocketException') ||
        formatted.contains('Failed host lookup') ||
        formatted.contains('Network is unreachable') ||
        formatted.contains('Connection refused')) {
      return 'No internet connection. Please check your WiFi or Data.';
    }

    // Supabase / Postgrest
    if (error is PostgrestException) {
      if (error.code == 'PGRST205') {
        return 'System Error: Database configuration issue.';
      }
    }

    // Generic Timeouts
    if (formatted.contains('TimeoutException') ||
        formatted.contains('timed out')) {
      return 'Connection timed out. Please try again.';
    }

    // Generic 404
    if (formatted.contains('404')) {
      return 'Resource not found.';
    }

    // Fallback for very long technical errors
    if (formatted.length > 200) {
      // Log the real error to console for debug
      print('Long Error: $formatted');
      return 'An unexpected error occurred. Please try again later.';
    }

    return formatted; // Return original if it's short/unknown
  }
}
