import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Categorizes exceptions into user-friendly messages and displays them
/// as styled snackbar notifications.
class ErrorHandler {
  // Private constructor to prevent instantiation
  ErrorHandler._();

  /// Categorize an exception into a user-friendly error message.
  static String getMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      return _getAuthMessage(error);
    }
    if (error is FirebaseException) {
      return _getFirestoreMessage(error);
    }
    if (error is ArgumentError) {
      return 'Invalid data provided. Please check your input.';
    }
    if (error is FormatException) {
      return 'Invalid format. Please check your input.';
    }
    // Fallback
    return 'Something went wrong. Please try again.';
  }

  /// Show a categorized error as a styled snackbar.
  static void showSnackBar(BuildContext context, dynamic error) {
    final message = getMessage(error);

    // Determine severity for visual styling
    final isAuthError = error is FirebaseAuthException;
    final isNetworkError = _isNetworkError(error);

    Color backgroundColor;
    IconData icon;

    if (isNetworkError) {
      backgroundColor = Colors.orange.shade800;
      icon = Icons.wifi_off;
    } else if (isAuthError) {
      backgroundColor = Colors.red.shade700;
      icon = Icons.lock_outline;
    } else {
      backgroundColor = Colors.red.shade400;
      icon = Icons.error_outline;
    }

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 4),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
  }

  /// Show a plain message snackbar (for validation errors, etc).
  static void showSnackBarMessage(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    Color backgroundColor = Colors.orange,
    IconData icon = Icons.warning_amber_rounded,
  }) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: backgroundColor,
          duration: duration,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
  }

  /// Show a success snackbar with custom message.
  static void showSuccessSnackBar(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.green.shade600,
          duration: duration,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          dismissDirection: DismissDirection.horizontal,
        ),
      );
  }

  /// Map FirebaseAuth exceptions to user-friendly messages.
  static String _getAuthMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address format.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'requires-recent-login':
        return 'Please sign in again to continue.';
      case 'network-request-failed':
        return 'Unable to connect. Check your internet connection.';
      case 'invalid-credential':
        return 'Invalid login credentials. Please check your email and password.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  /// Map Firestore exceptions to user-friendly messages.
  static String _getFirestoreMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You do not have permission to perform this action.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'Service temporarily unavailable. Please try again.';
      case 'not-found':
        return 'The requested data was not found.';
      case 'already-exists':
        return 'This item already exists.';
      case 'resource-exhausted':
        return 'Too many requests. Please slow down.';
      case 'cancelled':
        return 'Operation was cancelled.';
      case 'data-loss':
        return 'Unexpected data loss occurred. Please contact support.';
      case 'unauthenticated':
        return 'Please sign in to continue.';
      case 'invalid-argument':
        return 'Invalid data provided. Please check your input.';
      case 'failed-precondition':
        return 'Operation failed due to current state. Please try again.';
      default:
        return e.message ?? 'Database error occurred. Please try again.';
    }
  }

  /// Check if the error is network-related.
  static bool _isNetworkError(dynamic error) {
    if (error is FirebaseAuthException &&
        error.code == 'network-request-failed') {
      return true;
    }
    if (error is FirebaseException &&
        (error.code == 'unavailable' || error.code == 'deadline-exceeded')) {
      return true;
    }
    if (error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('connection') ||
        error.toString().toLowerCase().contains('timeout')) {
      return true;
    }
    return false;
  }
}
