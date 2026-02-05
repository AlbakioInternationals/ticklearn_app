import 'package:flutter/material.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/app/router/coordinators/user_coordinator.dart';
import 'package:ticklearn_app/features/user/summary/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});
  final _nav = const UserNavCoordinator();

  @override
  Widget build(BuildContext context) {
    debugPrint("Build Summary Screen");

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              automaticallyImplyLeading: false,
              // SCROLL BEHAVIOR
              floating: true, // reappears when scrolling up
              snap: true, // snaps into view
              pinned: false,
              surfaceTintColor: Colors.transparent,

              expandedHeight: 130, // height when expanded
              flexibleSpace: FlexibleSpaceBar(
                background: TickLearnAppBar(
                  leadingActionIcon: Icons.arrow_back,
                  onLeadingActionTap: () => _nav.pop(context),
                  title: "Summary",
                  titleColor: AppColors.primary,
                  titleFontSize: 24.0,
                  subtitle: "Check your performance!",
                  subtitleFontSize: 20.0,
                  actionAsset: 'assets/images/logo_icon.png',
                  actionAssetHeight: 130,
                  height: 130,
                  background: AppColors.ticklearnAppBar,
                ),
              ),
            ),
          ];
        },

        // BODY (scrolls under appbar)
        body: const SummaryScreenBody(),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:ticklearn_app/app/constants/colors.dart';

// class ForgotScreen extends StatelessWidget {
//   ForgotScreen({super.key});
//   final _emailCtrl = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final size = MediaQuery.of(context).size;
//     final islandscape = MediaQuery.of(context).orientation;

//     return Scaffold(
//       body: Container(
//         width: size.width,
//         height: size.height,
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/images/bg_login.png'),
//             fit: BoxFit.fill,
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: 19.0,
//                 vertical: islandscape == Orientation.landscape ? 12.h : 155.h,
//               ),
//               child: Card(
//                 shadowColor: Colors.black,
//                 elevation: 5.0,
//                 color: Colors.white,
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 20.0,
//                     vertical: 34.0,
//                   ),
//                   child: Column(
//                     spacing: 3.0,
//                     children: [
//                       // title
//                       Text(
//                         "Forgot Password",
//                         style: theme.textTheme.headlineLarge?.copyWith(
//                           fontSize: 32,
//                         ),
//                       ),

//                       // sub-title
//                       Text(
//                         "Enter your email to receive an OTP",
//                         style: theme.textTheme.bodyLarge!.copyWith(
//                           color: AppColors.textSecondary,
//                           fontSize: 13.0,
//                         ),
//                       ),
//                       SizedBox(height: 15.h),

//                       //input field with title
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         spacing: 10.0,
//                         children: [
//                           Text(
//                             "Email Address",
//                             style: theme.textTheme.headlineSmall?.copyWith(
//                               fontSize: 16,
//                             ),
//                           ),
//                           TextFormField(
//                             controller: _emailCtrl,
//                             keyboardType: TextInputType.emailAddress,
//                             textInputAction: TextInputAction.done,
//                             cursorColor: AppColors.primary,
//                             decoration: InputDecoration(
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14.0),
//                                 borderSide: BorderSide(
//                                   color: const Color.fromARGB(54, 0, 0, 0),
//                                   width: 2.0,
//                                 ),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14.0),
//                                 borderSide: BorderSide(
//                                   color: AppColors.primary,
//                                   width: 2.0,
//                                 ),
//                               ),
//                               suffixIcon: Padding(
//                                 padding: const EdgeInsets.all(9.0),
//                                 child: Image.asset(
//                                   "assets/images/email.png",
//                                   height: 1,
//                                   width: 1,
//                                 ),
//                               ),
//                               hint: Text(
//                                 "your.email@example.com",
//                                 style: theme.textTheme.bodyLarge!.copyWith(
//                                   color: AppColors.textSecondary,
//                                   fontSize: 16.0,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       SizedBox(height: 10.h),
//                       // Button send OTP
//                       ElevatedButton(
//                         // onPressed: isLoading ? null : () => _handleLogin(),
//                         onPressed: () {},
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.primary,
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 18.w,
//                             vertical: 10.h,
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20.r),
//                           ),
//                           elevation: 0,
//                         ),
//                         child:
//                             // isLoading
//                             //     ? SizedBox(
//                             //         height: 20.h,
//                             //         width: 20.h,
//                             //         child: const CircularProgressIndicator(
//                             //           strokeWidth: 2,
//                             //           color: AppColors.background,
//                             //         ),
//                             //       )
//                             //     :
//                             Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Text(
//                                   'Send OTP',
//                                   style: TextStyle(
//                                     color: AppColors.background,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 17,
//                                   ),
//                                 ),
//                                 SizedBox(width: 8.w),
//                                 Icon(
//                                   Icons.arrow_forward_outlined,
//                                   color: AppColors.background,
//                                 ),
//                               ],
//                             ),
//                       ),
//                       SizedBox(height: 4.h),
//                       // Back to login
//                       Center(
//                         child: Column(
//                           children: [
//                             SizedBox(height: 6.h),
//                             GestureDetector(
//                               onTap: () {
//                                 context.go("/login");
//                               },
//                               child: Text.rich(
//                                 TextSpan(
//                                   text: "Back to ",
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                   children: [
//                                     TextSpan(
//                                       text: 'Login',
//                                       style: TextStyle(
//                                         color: AppColors.primary,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
