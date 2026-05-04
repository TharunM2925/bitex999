import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_theme.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bitex99 Admin'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Restaurants'),
              Tab(text: 'Agents'),
            ],
            labelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        body: TabBarView(
          children: [
            _buildRestaurantApprovalList(),
            _buildAgentApprovalList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantApprovalList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Annapurna Hotel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(4)),
                    child: const Text('Pending', style: TextStyle(color: Colors.orange, fontSize: 10)),
                  ),
                ],
              ),
              const Text('Owner: Shanthi Lal'),
              const Text('Town: KR Nagar'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildPhotoThumbnail('Signboard'),
                  const SizedBox(width: 8),
                  _buildPhotoThumbnail('Kitchen'),
                  const SizedBox(width: 8),
                  _buildPhotoThumbnail('FSSAI'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAgentApprovalList(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final status = userProvider.agentKycStatus;
    
    // In a real app we'd fetch a list of agents from Firebase. 
    // Here we just display the current user if they are an agent and their status is pending/approved/rejected.
    if (status == KycStatus.none) {
      return const Center(child: Text('No pending agent applications.'));
    }

    Color statusColor = Colors.orange;
    String statusText = 'Pending';
    if (status == KycStatus.approved) {
      statusColor = Colors.green;
      statusText = 'Approved';
    } else if (status == KycStatus.rejected) {
      statusColor = Colors.red;
      statusText = 'Rejected';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(userProvider.name.isEmpty ? 'John Doe (Agent)' : userProvider.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              Text('Phone: ${userProvider.phone}'),
              const Text('Vehicle: Bike (KA 09 AB 1234)'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildPhotoThumbnail('Aadhaar'),
                  const SizedBox(width: 8),
                  _buildPhotoThumbnail('RC Book'),
                ],
              ),
              const SizedBox(height: 16),
              if (status == KycStatus.pending) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showRejectDialog(context, userProvider),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          userProvider.updateAgentKycStatus(KycStatus.approved);
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context, UserProvider provider) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject KYC'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(
            hintText: 'Enter rejection reason (e.g. Blurry ID proof)',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.updateAgentKycStatus(
                KycStatus.rejected,
                reason: reasonCtrl.text.trim().isEmpty ? 'Documents unclear.' : reasonCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(String label) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
      child: Center(child: Text(label, style: const TextStyle(fontSize: 10))),
    );
  }
}

