import '../../domain/entities/subscription.dart';

class CancellationStep {
  final String title;
  final String description;
  final String? link;

  const CancellationStep({
    required this.title,
    required this.description,
    this.link,
  });
}

class CancellationGuide {
  final String serviceName;
  final List<CancellationStep> steps;
  final String? directLink;

  const CancellationGuide({
    required this.serviceName,
    required this.steps,
    this.directLink,
  });
}

class CancellationHelperService {
  // Static database of cancellation guides
  // In MVP, this is a simple lookup. Post-MVP: could be user-contributed or AI-generated
  static final Map<String, CancellationGuide> _cancellationGuides = {
    'Netflix': CancellationGuide(
      serviceName: 'Netflix',
      directLink: 'https://www.netflix.com/account',
      steps: [
        const CancellationStep(
          title: 'Go to Account Settings',
          description: 'Visit netflix.com and sign in to your account',
        ),
        const CancellationStep(
          title: 'Navigate to Membership',
          description: 'Click on "Membership & Billing" section',
        ),
        const CancellationStep(
          title: 'Cancel Membership',
          description: 'Click "Cancel Membership" and follow the prompts',
        ),
      ],
    ),
    'Spotify': CancellationGuide(
      serviceName: 'Spotify',
      directLink: 'https://www.spotify.com/account/subscription',
      steps: [
        const CancellationStep(
          title: 'Go to Account Overview',
          description: 'Visit spotify.com/account and sign in',
        ),
        const CancellationStep(
          title: 'Find Subscription',
          description: 'Scroll to the "Subscription" section',
        ),
        const CancellationStep(
          title: 'Cancel Premium',
          description: 'Click "Cancel Premium" and confirm',
        ),
      ],
    ),
    'Apple': CancellationGuide(
      serviceName: 'Apple',
      steps: [
        const CancellationStep(
          title: 'Open Settings',
          description: 'On your iPhone/iPad, go to Settings app',
        ),
        const CancellationStep(
          title: 'Tap Your Name',
          description: 'Tap on your name at the top of Settings',
        ),
        const CancellationStep(
          title: 'Go to Subscriptions',
          description: 'Tap "Subscriptions"',
        ),
        const CancellationStep(
          title: 'Select and Cancel',
          description: 'Tap the subscription you want to cancel, then tap "Cancel Subscription"',
        ),
      ],
    ),
    'Adobe': CancellationGuide(
      serviceName: 'Adobe Creative Cloud',
      directLink: 'https://account.adobe.com/plans',
      steps: [
        const CancellationStep(
          title: 'Sign In to Adobe Account',
          description: 'Visit account.adobe.com and sign in',
        ),
        const CancellationStep(
          title: 'Go to Plans',
          description: 'Navigate to the "Plans" section',
        ),
        const CancellationStep(
          title: 'Manage Plan',
          description: 'Click "Manage plan" for your Creative Cloud subscription',
        ),
        const CancellationStep(
          title: 'Cancel Subscription',
          description: 'Click "Cancel plan" and follow the cancellation process',
        ),
      ],
    ),
    'Amazon Prime': CancellationGuide(
      serviceName: 'Amazon Prime',
      directLink: 'https://www.amazon.com/mc/pipelines/cancel',
      steps: [
        const CancellationStep(
          title: 'Go to Amazon Account',
          description: 'Visit amazon.com and sign in to your account',
        ),
        const CancellationStep(
          title: 'Open Prime Membership',
          description: 'Go to Account > Prime Membership',
        ),
        const CancellationStep(
          title: 'End Membership',
          description: 'Click "End membership" and confirm through the retention prompts',
        ),
      ],
    ),
    'Disney+': CancellationGuide(
      serviceName: 'Disney+',
      directLink: 'https://www.disneyplus.com/account',
      steps: [
        const CancellationStep(
          title: 'Go to Account',
          description: 'Visit disneyplus.com and go to your account page',
        ),
        const CancellationStep(
          title: 'Select Subscription',
          description: 'Click on your subscription under the Subscription section',
        ),
        const CancellationStep(
          title: 'Cancel Subscription',
          description: 'Click "Cancel Subscription" and confirm',
        ),
      ],
    ),
    'HBO Max': CancellationGuide(
      serviceName: 'HBO Max',
      directLink: 'https://play.max.com/settings/subscription',
      steps: [
        const CancellationStep(
          title: 'Open Settings',
          description: 'Go to max.com, sign in, and open Settings',
        ),
        const CancellationStep(
          title: 'Manage Subscription',
          description: 'Click on "Subscription" in the settings menu',
        ),
        const CancellationStep(
          title: 'Cancel',
          description: 'Click "Cancel Subscription" and follow the prompts',
        ),
      ],
    ),
    'YouTube Premium': CancellationGuide(
      serviceName: 'YouTube Premium',
      directLink: 'https://www.youtube.com/paid_memberships',
      steps: [
        const CancellationStep(
          title: 'Go to Memberships',
          description: 'Visit youtube.com/paid_memberships and sign in',
        ),
        const CancellationStep(
          title: 'Manage Membership',
          description: 'Click "Manage membership" next to YouTube Premium',
        ),
        const CancellationStep(
          title: 'Deactivate',
          description: 'Click "Deactivate" and confirm cancellation',
        ),
      ],
    ),
    'Hulu': CancellationGuide(
      serviceName: 'Hulu',
      directLink: 'https://secure.hulu.com/account',
      steps: [
        const CancellationStep(
          title: 'Sign In to Hulu',
          description: 'Go to secure.hulu.com/account and sign in',
        ),
        const CancellationStep(
          title: 'Cancel Subscription',
          description: 'Click "Cancel" under the Your Subscription section',
        ),
        const CancellationStep(
          title: 'Confirm',
          description: 'Review the cancellation details and confirm',
        ),
      ],
    ),
    'Microsoft 365': CancellationGuide(
      serviceName: 'Microsoft 365',
      directLink: 'https://account.microsoft.com/services',
      steps: [
        const CancellationStep(
          title: 'Go to Microsoft Account',
          description: 'Visit account.microsoft.com/services and sign in',
        ),
        const CancellationStep(
          title: 'Find Subscription',
          description: 'Locate your Microsoft 365 subscription',
        ),
        const CancellationStep(
          title: 'Manage',
          description: 'Click "Manage" then "Cancel subscription"',
        ),
        const CancellationStep(
          title: 'Confirm Cancellation',
          description: 'Follow the prompts to confirm your cancellation',
        ),
      ],
    ),
    'Dropbox': CancellationGuide(
      serviceName: 'Dropbox',
      directLink: 'https://www.dropbox.com/account/plan',
      steps: [
        const CancellationStep(
          title: 'Go to Plan Settings',
          description: 'Visit dropbox.com/account/plan and sign in',
        ),
        const CancellationStep(
          title: 'Downgrade',
          description: 'Click "Downgrade plan" or "Cancel plan"',
        ),
        const CancellationStep(
          title: 'Confirm',
          description: 'Follow the downgrade prompts to revert to free',
        ),
      ],
    ),
    'Notion': CancellationGuide(
      serviceName: 'Notion',
      directLink: 'https://www.notion.so/my-account',
      steps: [
        const CancellationStep(
          title: 'Open Settings',
          description: 'Go to Settings & Members in your Notion workspace',
        ),
        const CancellationStep(
          title: 'Go to Plans',
          description: 'Click on "Plans" in the sidebar',
        ),
        const CancellationStep(
          title: 'Downgrade',
          description: 'Click "Downgrade" to switch to the free plan',
        ),
      ],
    ),
    'Slack': CancellationGuide(
      serviceName: 'Slack',
      directLink: 'https://slack.com/account/settings',
      steps: [
        const CancellationStep(
          title: 'Go to Workspace Settings',
          description: 'Open your workspace settings as an admin',
        ),
        const CancellationStep(
          title: 'Billing',
          description: 'Navigate to Billing > Manage subscription',
        ),
        const CancellationStep(
          title: 'Cancel',
          description: 'Switch to Free plan or cancel the subscription',
        ),
      ],
    ),
    'ChatGPT Plus': CancellationGuide(
      serviceName: 'ChatGPT Plus',
      directLink: 'https://chat.openai.com/#settings',
      steps: [
        const CancellationStep(
          title: 'Open Settings',
          description: 'Go to chat.openai.com and click your profile > Settings',
        ),
        const CancellationStep(
          title: 'Manage Subscription',
          description: 'Click on "Manage my subscription"',
        ),
        const CancellationStep(
          title: 'Cancel Plan',
          description: 'Click "Cancel plan" in the billing portal',
        ),
      ],
    ),
    'Claude Pro': CancellationGuide(
      serviceName: 'Claude Pro',
      directLink: 'https://claude.ai/settings',
      steps: [
        const CancellationStep(
          title: 'Open Settings',
          description: 'Go to claude.ai and click Settings',
        ),
        const CancellationStep(
          title: 'Billing',
          description: 'Navigate to the Billing section',
        ),
        const CancellationStep(
          title: 'Cancel',
          description: 'Click "Cancel subscription" and confirm',
        ),
      ],
    ),
    'Paramount+': CancellationGuide(
      serviceName: 'Paramount+',
      directLink: 'https://www.paramountplus.com/account/',
      steps: [
        const CancellationStep(
          title: 'Go to Account',
          description: 'Visit paramountplus.com/account and sign in',
        ),
        const CancellationStep(
          title: 'Cancel Subscription',
          description: 'Click "Cancel subscription" under your plan details',
        ),
        const CancellationStep(
          title: 'Confirm',
          description: 'Follow the prompts to complete cancellation',
        ),
      ],
    ),
    'Peacock': CancellationGuide(
      serviceName: 'Peacock',
      directLink: 'https://www.peacocktv.com/account/plans',
      steps: [
        const CancellationStep(
          title: 'Go to Account',
          description: 'Visit peacocktv.com and go to Account > Plans',
        ),
        const CancellationStep(
          title: 'Change Plan',
          description: 'Click "Change plan" or "Cancel plan"',
        ),
        const CancellationStep(
          title: 'Confirm',
          description: 'Confirm your cancellation',
        ),
      ],
    ),
    'Gym': CancellationGuide(
      serviceName: 'Gym',
      steps: [
        const CancellationStep(
          title: 'Review Your Contract',
          description: 'Check your membership agreement for cancellation terms and notice period',
        ),
        const CancellationStep(
          title: 'Visit In Person or Write',
          description: 'Many gyms require in-person cancellation or a written letter',
        ),
        const CancellationStep(
          title: 'Send Certified Mail',
          description: 'If mailing, send via certified mail for proof of cancellation',
        ),
        const CancellationStep(
          title: 'Get Confirmation',
          description: 'Always get written confirmation of your cancellation',
        ),
      ],
    ),
    'NordVPN': CancellationGuide(
      serviceName: 'NordVPN',
      directLink: 'https://my.nordaccount.com/dashboard/nordvpn/',
      steps: [
        const CancellationStep(
          title: 'Sign In',
          description: 'Go to my.nordaccount.com and sign in',
        ),
        const CancellationStep(
          title: 'Go to Billing',
          description: 'Navigate to the Billing section',
        ),
        const CancellationStep(
          title: 'Cancel Auto-Renewal',
          description: 'Click "Cancel automatic payments" and confirm',
        ),
      ],
    ),
  };

  CancellationGuide? getCancellationGuide(Subscription subscription) {
    // Try exact match first
    if (_cancellationGuides.containsKey(subscription.serviceName)) {
      return _cancellationGuides[subscription.serviceName];
    }

    // Try case-insensitive match
    final nameLower = subscription.serviceName.toLowerCase();
    for (final entry in _cancellationGuides.entries) {
      if (entry.key.toLowerCase() == nameLower) {
        return entry.value;
      }
    }

    // Try partial/contains match (e.g. "Apple Music" matches "Apple")
    for (final entry in _cancellationGuides.entries) {
      final keyLower = entry.key.toLowerCase();
      if (nameLower.contains(keyLower) || keyLower.contains(nameLower)) {
        return entry.value;
      }
    }

    // Return generic guide
    return CancellationGuide(
      serviceName: subscription.serviceName,
      steps: [
        CancellationStep(
          title: 'Visit Service Website',
          description: 'Go to ${subscription.serviceName}\'s official website',
        ),
        const CancellationStep(
          title: 'Sign In',
          description: 'Sign in to your account',
        ),
        const CancellationStep(
          title: 'Find Account Settings',
          description: 'Look for Account, Settings, or Subscription section',
        ),
        const CancellationStep(
          title: 'Cancel Subscription',
          description: 'Follow the cancellation process provided by the service',
        ),
      ],
    );
  }
}
