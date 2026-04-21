import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:taxiapp_mobile/core/services/image_helpers.dart';
import 'package:taxiapp_mobile/network/api_config.dart';
import 'package:taxiapp_mobile/shared/providers/common_providers.dart';

import '../../../../translations/locale_keys.g.dart';
import '../../../shared/helpers/app_assets.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/utils/validation.dart';
import '../../../shared/widgets/button.dart';
import '../../../shared/widgets/loader.dart';
import '../../../shared/widgets/padding.dart';
import '../../../shared/widgets/primary_text_field.dart';
import '../../../shared/widgets/svg_widget.dart';
import '../../../shared/widgets/toast.dart';
import '../providers/auth_provider.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInPage> {
  late final GlobalKey<FormState> _formKey;
  late Future<_BackendStatus> _backendStatusFuture;

  String? _username;
  String? _password;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _backendStatusFuture = _loadBackendStatus();
  }

  @override
  void dispose() {
    // Flutter automatically disposes FormState, no need to call manually
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompactHeight = screenSize.height < 720;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Loader(
          isLoading: ref.watch(authStateNotifierProvider).isLoading,
          child: Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).height,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  PRIMARY_DARK_COLOR,
                  PRIMARY_COLOR,
                  Color(0xFF063A43),
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 28.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54.w,
                          height: 54.w,
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 24.r,
                                offset: Offset(0, 12.h),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            LOGO_IMAGE,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const HorizontalSpace(space: 14),
                        Expanded(
                          child: Text(
                            'SparTrans Driver',
                            style: Theme.of(context)
                                .primaryTextTheme
                                .displayLarge!
                                .copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ),
                      ],
                    ),
                    VerticalSpace(space: isCompactHeight ? 24 : 46),
                    Text(
                      LocaleKeys.driver_login.tr(),
                      style: Theme.of(context)
                          .primaryTextTheme
                          .titleMedium!
                          .copyWith(
                            color: Colors.white,
                            fontSize: isCompactHeight ? 28.sp : 34.sp,
                            height: 1.08,
                          ),
                    ),
                    if (!isCompactHeight) ...[
                      const VerticalSpace(space: 12),
                      Text(
                        LocaleKeys.sign_in_description.tr(),
                        style: Theme.of(context)
                            .primaryTextTheme
                            .bodyLarge!
                            .copyWith(
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.5,
                            ),
                      ),
                    ],
                    VerticalSpace(space: isCompactHeight ? 18 : 28),
                    Form(
                      key: _formKey,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(22.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 36.r,
                              offset: Offset(0, 20.h),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.login.tr(),
                              style: Theme.of(context)
                                  .primaryTextTheme
                                  .displayLarge!
                                  .copyWith(fontWeight: FontWeight.w900),
                            ),
                            const VerticalSpace(space: 8),
                            Text(
                              'Secure access for active drivers.',
                              style: Theme.of(context)
                                  .primaryTextTheme
                                  .bodyMedium!
                                  .copyWith(
                                    color: SECONDARY_TEXT_COLOR,
                                    height: 1.45,
                                  ),
                            ),
                            if (!kReleaseMode) ...[
                              const VerticalSpace(space: 10),
                              Text(
                                'Server: $BASE_URL',
                                style: Theme.of(context)
                                    .primaryTextTheme
                                    .bodySmall!
                                    .copyWith(
                                      color: SECONDARY_TEXT_COLOR,
                                      fontSize: 11.sp,
                                    ),
                              ),
                            ],
                            const VerticalSpace(space: 10),
                            FutureBuilder<_BackendStatus>(
                              future: _backendStatusFuture,
                              builder: (context, snapshot) {
                                final status =
                                    snapshot.data ?? _BackendStatus.loading();

                                return _BackendStatusCard(
                                  status: status,
                                  onRefresh: () {
                                    setState(() {
                                      _backendStatusFuture =
                                          _loadBackendStatus();
                                    });
                                  },
                                );
                              },
                            ),
                            const VerticalSpace(space: 28),
                            PrimaryTextField(
                              label: LocaleKeys.enter_email.tr(),
                              hintText: LocaleKeys.email.tr(),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SvgWidget(
                                  imagePath: USER_ICON,
                                  width: 10.w,
                                  height: 10.w,
                                  color: PRIMARY_COLOR,
                                ),
                              ),
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return LocaleKeys.required.tr();
                                }

                                if (!isEmailValid(value)) {
                                  return LocaleKeys.email_not_valid.tr();
                                }
                                return null;
                              },
                              onChanged: (uName) =>
                                  _username = uName.trim().toLowerCase(),
                            ),
                            const VerticalSpace(space: 22),
                            PrimaryTextField(
                              label: LocaleKeys.enter_password.tr(),
                              hintText: "*********",
                              obscureText: true,
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SvgWidget(
                                  imagePath: LOCK_ICON,
                                  width: 10.w,
                                  height: 10.w,
                                  color: PRIMARY_COLOR,
                                ),
                              ),
                              suffixIcon: SuffixIcon.PASSWORD,
                              validator: getPasswordValidationError,
                              onChanged: (pwd) => _password = pwd,
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  foregroundColor: PRIMARY_COLOR,
                                ),
                                onPressed: () {
                                  openUrl(ApiConfig.forgotPasswordUrl);
                                },
                                child: Text(
                                  LocaleKeys.forgot_password.tr(),
                                  style: TextStyle(
                                    color: PRIMARY_COLOR,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const VerticalSpace(space: 24),
                            Button(
                              label: LocaleKeys.login.tr(),
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  _formKey.currentState!.save();

                                  FocusManager.instance.primaryFocus?.unfocus();

                                  final fcmToken = await ref
                                      .read(remoteNotificationServiceProvider)
                                      .getFCMToken();

                                  ref
                                      .read(authStateNotifierProvider.notifier)
                                      .signIn(
                                        email: _username!.trim().toLowerCase(),
                                        password: _password!,
                                        fcmToken: fcmToken ?? '',
                                        onError: (error) => showErrorSnackBar(
                                            context,
                                            message: error),
                                      );
                                }
                              },
                            )
                          ],
                        ),
                      ),
                    ),
                    const VerticalSpace(space: 28),
                    const _AuthFeaturePill(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<_BackendStatus> _loadBackendStatus() async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        validateStatus: (status) => status != null && status < 500,
        headers: {'X-Timezone': 'Europe/Vienna'},
      ),
    );

    try {
      final response = await dio.get('$BASE_URL/health');

      if (response.statusCode == 200) {
        return const _BackendStatus(
          label: 'Backend reachable',
          detail: 'The login API is reachable from this device.',
          color: Color(0xFF0D9F6E),
          icon: Icons.cloud_done_outlined,
        );
      }

      return _BackendStatus(
        label: 'Backend responded unexpectedly',
        detail:
            'Status ${response.statusCode}: ${response.statusMessage ?? 'Unknown'}',
        color: const Color(0xFFC67B00),
        icon: Icons.cloud_queue_outlined,
      );
    } on DioException catch (error) {
      return _BackendStatus(
        label: 'Backend not reachable',
        detail: error.message ?? 'Connection failed before login.',
        color: const Color(0xFFD14343),
        icon: Icons.cloud_off_outlined,
      );
    } catch (error) {
      return _BackendStatus(
        label: 'Backend check failed',
        detail: error.toString(),
        color: const Color(0xFFD14343),
        icon: Icons.error_outline,
      );
    } finally {
      dio.close();
    }
  }
}

class _BackendStatus {
  final String label;
  final String detail;
  final Color color;
  final IconData icon;
  final bool isLoading;

  const _BackendStatus({
    required this.label,
    required this.detail,
    required this.color,
    required this.icon,
    this.isLoading = false,
  });

  factory _BackendStatus.loading() => const _BackendStatus(
        label: 'Checking backend',
        detail: 'Testing the login server connection for this device.',
        color: Color(0xFF5A6672),
        icon: Icons.sync,
        isLoading: true,
      );
}

class _BackendStatusCard extends StatelessWidget {
  final _BackendStatus status;
  final VoidCallback onRefresh;

  const _BackendStatusCard({
    required this.status,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: status.color.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Icon(
              status.icon,
              size: 18.w,
              color: status.color,
            ),
          ),
          const HorizontalSpace(space: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style:
                      Theme.of(context).primaryTextTheme.bodyMedium!.copyWith(
                            color: status.color,
                            fontWeight: FontWeight.w800,
                          ),
                ),
                SizedBox(height: 4.h),
                Text(
                  status.detail,
                  style: Theme.of(context).primaryTextTheme.bodySmall!.copyWith(
                        color: SECONDARY_TEXT_COLOR,
                        height: 1.35,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: status.isLoading ? null : onRefresh,
            visualDensity: VisualDensity.compact,
            icon: status.isLoading
                ? SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: status.color,
                    ),
                  )
                : Icon(
                    Icons.refresh,
                    size: 18.w,
                    color: status.color,
                  ),
          ),
        ],
      ),
    );
  }
}

class _AuthFeaturePill extends StatelessWidget {
  const _AuthFeaturePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 14.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: Colors.white,
            size: 22.w,
          ),
          const HorizontalSpace(space: 12),
          Expanded(
            child: Text(
              'Time tracking, vehicle tasks and route updates in one place.',
              style: Theme.of(context).primaryTextTheme.bodyMedium!.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
