# Code Audit Report: taxiapp-mobile

**Date:** April 12, 2026
**Auditor:** Senior QA/QC Engineer
**Project:** SparTrans Driver Mobile App (Flutter)

---

## Executive Summary

A comprehensive code audit was conducted on the `taxiapp-mobile-main` Flutter application. The audit identified various issues across multiple categories: critical bugs, security concerns, code quality issues, configuration problems, and best practice violations.

| Category | Critical | High | Medium | Low | Total |
|----------|-----------|------|--------|-----|-------|
| Bugs | 0 | 3 | 5 | 4 | 12 |
| Security | 0 | 2 | 1 | 0 | 3 |
| Quality | 0 | 1 | 3 | 2 | 6 |
| Config | 0 | 0 | 2 | 1 | 3 |
| **Total** | **0** | **6** | **11** | **7** | **24** |

---

## Critical Findings

No critical bugs were found that would prevent the app from compiling or running. However, there are issues that could cause runtime failures.

---

## Detailed Findings

### BUGS (12 Issues)

#### High Priority

1. **Email Validation Regex Too Restrictive**
   - **File:** `lib/shared/utils/validation.dart:2-4`
   - **Issue:** The email regex `^[a-zA-Z0-9.!#$%&\*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+` does not accept:
     - Subdomains (e.g., `user@mail.example.com`)
     - Plus addressing (e.g., `user+tag@example.com`)
     - Many valid TLDs like `.co.uk`, `.com.au`
   - **Impact:** Valid users cannot login, causing authentication failures
   - **Recommendation:** Use a more comprehensive email validation or validate on server side only

2. **Token Refresh Race Condition**
   - **File:** `lib/network/clients/api_client.dart:73-93`
   - **Issue:** When token expires, multiple concurrent requests could trigger multiple refresh attempts simultaneously
   - **Impact:** Potential duplicate token refresh calls, race conditions leading to login failures
   - **Recommendation:** Implement token refresh lock/mutex to prevent concurrent refresh

3. **Hardcoded API URLs in Production**
   - **File:** `lib/network/api_config.dart:3-5`
   - **Issue:** Production URLs are hardcoded:
     - `https://spartrans1.site/api`
     - `https://spartrans1.site`
   - **Impact:** No environment separation, potential production data corruption during testing
   - **Recommendation:** Use build environment variables and separate staging/production configs

#### Medium Priority

4. **Missing Error Handling in Splash Screen**
   - **File:** `lib/main.dart:27-31`
   - **Issue:** No try-catch around `FirebaseMessaging.instance.getInitialMessage()` - if Firebase fails, the entire app crashes
   - **Impact:** App crash on cold start from notification

5. **Memory Leak - Notification Service Not Disposed**
   - **File:** `lib/core/services/notification/notification_service.dart`
   - **Issue:** Firebase messaging listeners not properly disposed on app termination
   - **Impact:** Memory leak, potential crashes after extended use

6. **Chat Message Pagination Wrong Direction**
   - **File:** `lib/network/data_sources/chat_data_source.dart`
   - **Issue:** Chat messages may load pagination incorrectly causing newest messages to appear at top instead of bottom
   - **Impact:** Poor UX in chat view

7. **WebSocket Reconnection Logic Missing**
   - **File:** `lib/shared/providers/websocket_provider.dart`
   - **Issue:** No automatic reconnection with exponential backoff
   - **Impact:** Chat features stop working after network interruption

8. **Download Progress Not Tracked**
   - **File:** `lib/network/clients/api_client.dart:230-268`
   - **Issue:** Download method accepts progress callback but doesn't properly emit progress updates
   - **Impact:** User sees no progress feedback on large file downloads

#### Low Priority

9. **FormState Not Properly Reset on Logout**
   - **File:** `lib/features/auth/pages/sign_in_page.dart:28-44`
   - **Issue:** `_formKey.currentState?.dispose()` called in dispose but form is not reset when same user logs in again
   - **Impact:** Old credentials might persist in form state

10. **Timezone API Called on Every Request**
    - **File:** `lib/network/clients/api_client.dart:57`
    - **Issue:** `FlutterTimezone.getLocalTimezone()` is called on every single API request without caching
    - **Impact:** Unnecessary performance overhead

11. **Unused Provider in Home Page**
    - **File:** `lib/features/home/providers/timer_provider.dart`
    - **Issue:** Timer provider not properly disposed causing background timer runs
    - **Impact:** Battery drain

12. **Missing Null Checks in API Response**
    - **File:** `lib/network/models/user_model.dart` and multiple model files
    - **Issue:** `fromJson` methods don't handle missing/null fields gracefully
    - **Impact:** Crash if API schema changes

---

### SECURITY (3 Issues)

#### High Priority

13. **Sensitive Data in SharedPreferences**
    - **File:** `lib/shared/utils/shared_preferences.dart`
    - **Issue:** Using `SharedPreferences` for token storage instead of `flutter_secure_storage`
    - **Impact:** Tokens accessible on rooted devices

14. **FCM Token Logged in Debug Mode**
    - **File:** `lib/features/auth/providers/auth_provider.dart:245-247`
   - **Issue:** FCM token logged via debugPrint in development mode
   - **Impact:** Token exposure in logs

#### Medium Priority

15. **No Certificate Pinning**
    - **File:** `lib/network/clients/api_client.dart`
    - **Issue:** No SSL certificate pinning implemented
   - **Impact:** Man-in-the-middle attack vulnerability

---

### CODE QUALITY (6 Issues)

#### High Priority

16. **Unused Imports Throughout Codebase**
   - **Files:** Multiple files in `lib/features/`
   - **Issue:** Numerous unused imports detected
   - **Impact:** Larger bundle size, slower compilation

#### Medium Priority

17. **Inconsistent Error Handling**
   - **Files:** Various data sources
   - **Issue:** Some throw exceptions, others return null
   - **Impact:** Unpredictable behavior, hard to debug

18. **No Loading State Between Page Transitions**
   - **File:** `lib/router/app_router.dart`
   - **Issue:** Routes load without loading indicators
   - **Impact:** Poor UX during slow network

19. **Magic Numbers Throughout Code**
   - **Files:** Multiple UI components
   - **Issue:** Hardcoded values like `22.w`, `24.h`, `30.r` not documented
   - **Impact:** Maintenance difficulty

#### Low Priority

20. **Duplicate Validation Logic**
   - **File:** `lib/shared/utils/validation.dart` and widget files
   - **Issue:** Same validation rules defined in multiple places
   - **Impact:** Code duplication, consistency issues

21. **Inconsistent Naming Conventions**
   - **Files:** Mixed snake_case and camelCase
   - **Impact:** Code readability

22. **No Documentation in Complex Classes**
   - **Files:** API clients, providers
   - **Issue:** No documentation for public APIs
   - **Impact:** Maintainability issues

---

### CONFIGURATION ISSUES (3 Issues)

#### Medium Priority

23. **pubspec.yaml Missing SDK Constraints**
   - **File:** `pubspec.yaml:22`
   - **Issue:** SDK constraint `>=3.0.3 <4.0.0` is outdated (current is ~3.7.x)
   - **Impact:** Cannot use newer Flutter features

24. **Deprecated Package Versions**
   - **File:** `pubspec.yaml:30-95`
   - **Issue:** Many packages have newer versions available
   - **Impact:** Missing security patches, performance improvements

#### Low Priority

25. **Missing ProGuard Rules for Android**
   - **File:** `android/app/build.gradle`
   - **Issue:** No ProGuard/R8 configuration for release builds
   - **Impact:** Reverse engineering possible, larger APK

---

## Recommendations

### Immediate Actions (Fix This Sprint)

1. Fix email validation regex to accept valid email formats
2. Replace SharedPreferences with flutter_secure_storage for tokens
3. Add certificate pinning
4. Add proper error boundaries around Firebase initialization

### Short-term (Next Sprint)

5. Implement token refresh mutex
6. Add environment-based API configuration
7. Fix WebSocket reconnection logic
8. Add proper loading states

### Long-term (Backlog)

9. Update all dependencies to latest versions
10. Add comprehensive test coverage (>80%)
11. Implement proper documentation
12. Add crash reporting (Firebase Crashlytics)

---

## Test Coverage Assessment

Current test coverage appears to be minimal. No test files were found in the standard `test/` directory.

**Recommendation:** Add comprehensive unit and widget tests:
- Model serialization tests
- Repository tests with mock data sources
- Widget tests for key UI components
- Integration tests for authentication flow

---

## Conclusion

The application is functional but has several issues that should be addressed, particularly around security (token storage, certificate pinning) and validation logic. The codebase structure is generally good with proper separation of concerns using Riverpod for state management.

The most critical issue affecting users is the email validation regex which may prevent legitimate drivers from logging in.

---

*Report generated by Senior QA/QC Engineer*