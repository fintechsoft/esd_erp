import 'package:esderp/module/view/category/category.dart';
import 'package:esderp/module/view/home/add_order_page.dart';
import 'package:esderp/module/view/home/home.dart';
import 'package:esderp/module/view/purchase/add_purchase_page.dart';
import 'package:esderp/module/view/search/searchpage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';
import 'package:esderp/module/controller/auth_controller.dart';
import 'package:esderp/module/controller/dashboard_controller.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Register controller if not already done in your bindings
    final DashboardController dash = Get.isRegistered<DashboardController>()
        ? Get.find()
        : Get.put(DashboardController());
    final AuthController auth = Get.find();

    final String username = auth.authModel.value.user?.username ?? 'User';
    final String initials = _getInitials(username);
    final String greeting = _getGreeting();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(username, initials, greeting, dash),
            Expanded(
              child: Obx(() {
                if (dash.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (dash.error.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_off_outlined,
                            size: 48, color: kLightText),
                        getVerticalSpace(12),
                        Text(
                          'Could not load dashboard',
                          style: GoogleFonts.jost(
                              fontSize: getTextSize(15), color: kLightText),
                        ),
                        getVerticalSpace(12),
                        ElevatedButton.icon(
                          onPressed: dash.loadDashboard,
                          icon: const Icon(Icons.refresh),
                          label: Text('Retry',
                              style: GoogleFonts.jost()),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: dash.loadDashboard,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    children: [
                      _sectionLabel('Today\'s summary'),
                      getVerticalSpace(10),
                      _buildStatsGrid(dash),
                      getVerticalSpace(20),
                      _buildQuickActions(context),
                      getVerticalSpace(20),
                      _buildRecentOrders(dash),
                      getVerticalSpace(20),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader(
      String username,
      String initials,
      String greeting,
      DashboardController dash,
      ) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: GoogleFonts.jost(
                  fontSize: getTextSize(13),
                  fontWeight: FontWeight.w400,
                  color: kLightText,
                ),
              ),
              getVerticalSpace(2),
              Text(
                username,
                style: GoogleFonts.jost(
                  fontSize: getTextSize(18),
                  fontWeight: FontWeight.w700,
                  color: kDark,
                ),
              ),
            ],
          ),
          Row(
            children: [
              // Refresh button
              Obx(() => dash.isLoading.value
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : GestureDetector(
                onTap: dash.loadDashboard,
                child: Icon(Icons.refresh_outlined,
                    color: kLightText, size: 22),
              )),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE6F1FB),
                child: Text(
                  initials,
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(14),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF185FA5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Section label ────────────────────────────────────────────────────────

  Widget _sectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.jost(
        fontSize: getTextSize(11),
        fontWeight: FontWeight.w600,
        color: kLightText,
        letterSpacing: 0.8,
      ),
    );
  }

  // ─── Stats grid ───────────────────────────────────────────────────────────

  Widget _buildStatsGrid(DashboardController dash) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      childAspectRatio: 1.55,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _statCard(
          icon: Icons.shopping_bag_outlined,
          iconBg: const Color(0xFFE6F1FB),
          iconColor: const Color(0xFF185FA5),
          value: dash.todayOrdersCount.value.toString(),
          label: 'Orders today',
          trendText: 'From API live',
          trendColor: const Color(0xFF3B6D11),
        ),
        _statCard(
          icon: Icons.access_time_outlined,
          iconBg: const Color(0xFFFAEEDA),
          iconColor: const Color(0xFF854F0B),
          value: dash.pendingCount.value.toString(),
          label: 'Pending',
          trendText: 'Awaiting delivery',
          trendColor: const Color(0xFF854F0B),
        ),
        _statCard(
          icon: Icons.people_outline,
          iconBg: const Color(0xFFEAF3DE),
          iconColor: const Color(0xFF3B6D11),
          value: dash.totalCustomers.value.toString(),
          label: 'Customers',
          trendText: 'Total registered',
          trendColor: const Color(0xFF3B6D11),
        ),
        _statCard(
          icon: Icons.inventory_2_outlined,
          iconBg: const Color(0xFFFCEBEB),
          iconColor: const Color(0xFFA32D2D),
          value: dash.lowStockCount.value.toString(),
          label: 'Low stock',
          trendText: dash.lowStockCount.value > 0
              ? 'Reorder needed'
              : 'Stock OK',
          trendColor: dash.lowStockCount.value > 0
              ? const Color(0xFFA32D2D)
              : const Color(0xFF3B6D11),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
    required String trendText,
    required Color trendColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
      Column(
      crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              value,
              style: GoogleFonts.jost(
                fontSize: getTextSize(18),
                fontWeight: FontWeight.w700,
                color: kDark,
                height: 1.1,
              ),
            ),
            getVerticalSpace(2),
            Text(
              label,
              style: GoogleFonts.jost(
                fontSize: getTextSize(10),
                color: kLightText,
              ),
            ),
            getVerticalSpace(3),
            Text(
              trendText,
              style: GoogleFonts.jost(
                fontSize: getTextSize(8),
                color: trendColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ]
            ),



        ],
      ),
    );
  }

  // ─── Quick actions ────────────────────────────────────────────────────────

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'label': 'New Order',
        'icon': Icons.add_circle_outline,
        'iconBg': const Color(0xFFE6F1FB),
        'iconColor': const Color(0xFF185FA5),
        'onTap': () async {
          final int? selectedCompany = await showModalBottomSheet<int>(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (_) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E5EA),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  getVerticalSpace(16),
                  Text(
                    'Select Company',
                    style: GoogleFonts.jost(
                      fontSize: getTextSize(16),
                      fontWeight: FontWeight.w700,
                      color: kDark,
                    ),
                  ),
                  getVerticalSpace(4),
                  Text(
                    'Choose which company this order is for',
                    style: GoogleFonts.jost(
                      fontSize: getTextSize(12),
                      color: kLightText,
                    ),
                  ),
                  getVerticalSpace(16),
                  // Company options
                  ...[
                    {'id': 1, 'name': 'ESD',    'icon': Icons.business_outlined},
                    {'id': 2, 'name': 'Himani', 'icon': Icons.store_outlined},
                    {'id': 3, 'name': 'EP',     'icon': Icons.apartment_outlined},
                  ].map((company) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    leading: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F1FB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        company['icon'] as IconData,
                        color: const Color(0xFF185FA5),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      company['name'] as String,
                      style: GoogleFonts.jost(
                        fontSize: getTextSize(14),
                        fontWeight: FontWeight.w600,
                        color: kDark,
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios,
                        size: 14, color: Color(0xFF8E8E93)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    onTap: () => Navigator.pop(context, company['id'] as int),
                  )).toList(),
                ],
              ),
            ),
          );

          // User dismissed without picking
          if (selectedCompany == null) return;

          final companyNames = ['', 'ESD', 'Himani', 'EP'];

          final result = await Get.to(() => AddOrderPage(
            company: selectedCompany,
            companyName: companyNames[selectedCompany],
          ));

          // Refresh orders list if order was saved
          if (result == true) {
            // If DashboardController is active, reload dashboard too
            if (Get.isRegistered<DashboardController>()) {
              Get.find<DashboardController>().loadDashboard();
            }
          }
        },
      },
      {
        'label': 'Find Customer',
        'icon': Icons.person_search_outlined,
        'iconBg': const Color(0xFFEAF3DE),
        'iconColor': const Color(0xFF3B6D11),
        'onTap': () {
          Get.to(() => const CategoryPage());
        },
      },
      {
        'label': 'Add Purchase',
        'icon': Icons.local_shipping_outlined,
        'iconBg': const Color(0xFFFAEEDA),
        'iconColor': const Color(0xFF854F0B),
        'onTap': () {
          Get.to(() => const AddPurchasePage());
        },
      },
      {
        'label': 'Inventory',
        'icon': Icons.bar_chart_outlined,
        'iconBg': const Color(0xFFEEEDFE),
        'iconColor': const Color(0xFF534AB7),
        'onTap': () {
          Get.to(() => const SearchPage());
        },
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text(
              'Quick actions',
              style: GoogleFonts.jost(
                fontSize: getTextSize(14),
                fontWeight: FontWeight.w600,
                color: kDark,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: actions.map((action) {
                return GestureDetector(
                  onTap: action['onTap'] as VoidCallback,
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: action['iconBg'] as Color,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          action['icon'] as IconData,
                          color: action['iconColor'] as Color,
                          size: 24,
                        ),
                      ),
                      getVerticalSpace(6),
                      SizedBox(
                        width: 64,
                        child: Text(
                          action['label'] as String,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.jost(
                            fontSize: getTextSize(11),
                            color: kDark,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Recent orders ────────────────────────────────────────────────────────

  Widget _buildRecentOrders(DashboardController dash) {
    final orders = dash.recentOrders;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 0.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent orders',
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(14),
                    fontWeight: FontWeight.w600,
                    color: kDark,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.to(() => HomePage());
                  },
                  child: Text(
                    'See all',
                    style: GoogleFonts.jost(
                      fontSize: getTextSize(13),
                      color: const Color(0xFF185FA5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No orders today',
                style: GoogleFonts.jost(
                    fontSize: getTextSize(13), color: kLightText),
              ),
            )
          else
            ...orders.asMap().entries.map((entry) {
              final i = entry.key;
              final order = entry.value;
              return Column(
                children: [
                  _orderRow(order),
                  if (i < orders.length - 1)
                    const Divider(height: 1, color: Color(0xFFF2F2F7)),
                ],
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _orderRow(DashboardOrder order) {
    final statusColors = _statusColors(order.status ?? 'New');
    final avatarColors = _avatarColors(order.initials);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: avatarColors['bg']!,
            child: Text(
              order.initials,
              style: GoogleFonts.jost(
                fontSize: getTextSize(12),
                fontWeight: FontWeight.w600,
                color: avatarColors['text']!,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName ?? 'Unknown',
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(13),
                    fontWeight: FontWeight.w600,
                    color: kDark,
                  ),
                ),
                getVerticalSpace(2),
                Text(
                  'ORD-${order.orderId}'
                      '${order.billingDetails != null ? ' · ${order.billingDetails}' : ''}',
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(11),
                    color: kLightText,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                order.grandTotal != null
                    ? 'Rs. ${order.grandTotal!.toStringAsFixed(0)}'
                    : '-',
                style: GoogleFonts.jost(
                  fontSize: getTextSize(13),
                  fontWeight: FontWeight.w600,
                  color: kDark,
                ),
              ),
              getVerticalSpace(3),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColors['bg']!,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  order.status ?? 'New',
                  style: GoogleFonts.jost(
                    fontSize: getTextSize(10),
                    fontWeight: FontWeight.w600,
                    color: statusColors['text']!,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 👋';
    if (hour < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }

  Map<String, Color> _statusColors(String status) {
    switch (status) {
      case 'Ready':
        return {
          'bg': const Color(0xFFEAF3DE),
          'text': const Color(0xFF3B6D11)
        };
      case 'Pending':
        return {
          'bg': const Color(0xFFFAEEDA),
          'text': const Color(0xFF854F0B)
        };
      case 'New':
      default:
        return {
          'bg': const Color(0xFFE6F1FB),
          'text': const Color(0xFF185FA5)
        };
    }
  }

  Map<String, Color> _avatarColors(String initials) {
    final code = initials.isNotEmpty ? initials.codeUnitAt(0) % 3 : 0;
    switch (code) {
      case 0:
        return {
          'bg': const Color(0xFFE1F5EE),
          'text': const Color(0xFF0F6E56)
        };
      case 1:
        return {
          'bg': const Color(0xFFFAEEDA),
          'text': const Color(0xFF854F0B)
        };
      case 2:
      default:
        return {
          'bg': const Color(0xFFEEEDFE),
          'text': const Color(0xFF534AB7)
        };
    }
  }
}