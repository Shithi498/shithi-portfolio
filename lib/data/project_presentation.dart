import '../model/project.dart';

class ProjectScreen {
  const ProjectScreen(this.asset, this.label);
  final String asset;
  final String label;
}

class ProjectPresentation {
  const ProjectPresentation({
    required this.overview,
    this.role,
    this.projectType,
    this.platform,
    this.architecture,
    this.integration,
    this.previewTechnologies,
    this.screens = const [],
    this.demoAvailable = true,
  });
  final String overview;
  final String? role;
  final String? projectType;
  final String? platform;
  final String? architecture;
  final String? integration;
  final List<String>? previewTechnologies;
  final List<ProjectScreen> screens;
  final bool demoAvailable;
}

ProjectPresentation presentationFor(Project project) => switch (project.title) {
  'MediFamily AI' => const ProjectPresentation(
    overview:
        'MediFamily AI is a cross-platform healthcare management application designed to simplify everyday medication management for individuals and families. It combines AI-powered medicine recognition, intelligent assistance, prescription scanning, medication reminders, inventory tracking, and emergency first aid guidance within a unified platform. The application integrates cloud-based data synchronization, secure authentication, a feature-specific AI credit system, and advertisement-based monetization.',
    role: 'Flutter Developer',
    projectType: 'Independent personal project',
    platform: 'Android & Web',
    architecture: 'MVVM + Provider',
    integration: 'Firebase, Groq AI API, Google AdMob',
    previewTechnologies: ['Flutter', 'Firebase', 'Groq AI'],
    screens: [
      ProjectScreen(
        'assets/projects/medifamily_ai/dashboard.webp',
        'Health Dashboard',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/ai_medicine_assistant.webp',
        'AI Medicine Assistant',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/medicine_scanner.webp',
        'Medicine Scanner',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/medicine_cabinet.webp',
        'Medicine Cabinet',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/prescription_scanner.webp',
        'Prescription Scanner',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/medication_reminders.webp',
        'Medication Reminders',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/family_management.webp',
        'Family Management',
      ),
      ProjectScreen(
        'assets/projects/medifamily_ai/ai_credit_wallet.webp',
        'AI Credit Wallet',
      ),
    ],
  ),
  'Field Force App' => const ProjectPresentation(
    overview:
        'A workforce management app for attendance, field activity, and location-aware work records. It combines geofenced check-in, background location updates, and timesheet workflows.',
    role: 'Flutter Developer',
    platform: 'Mobile',
    integration: 'JSON-RPC · REST API',
    screens: [
      ProjectScreen(
        'assets/projects/field_force/attendance.webp',
        'Attendance',
      ),
      ProjectScreen(
        'assets/projects/field_force/journey_map.webp',
        'Journey map',
      ),
      ProjectScreen('assets/projects/field_force/projects.webp', 'Projects'),
      ProjectScreen('assets/projects/field_force/timesheet.webp', 'Timesheets'),
      ProjectScreen(
        'assets/projects/field_force/attendance_history.webp',
        'Attendance history',
      ),
    ],
  ),
  'Sales Purchase App' => const ProjectPresentation(
    overview:
        'A Flutter shop management app that brings inventory, purchases, sales, invoices, and reports into one mobile workflow.',
    role: 'Flutter Developer',
    platform: 'Mobile',
    integration: 'Firebase · Backend integration',
    demoAvailable: false,
  ),
  'Discuss App' => const ProjectPresentation(
    overview:
        'A cross-platform messaging app connected to Odoo Discuss through JSON-RPC. It supports real-time conversations, channels, files, and audio/video communication.',
    role: 'Flutter Developer',
    platform: 'Mobile',
    integration: 'Odoo · JSON-RPC',
    screens: [
      ProjectScreen(
        'assets/projects/discuss/conversations.webp',
        'Conversations',
      ),
      ProjectScreen(
        'assets/projects/discuss/channel_chat.webp',
        'Channel chat',
      ),
      ProjectScreen(
        'assets/projects/discuss/reactions.webp',
        'Message reactions',
      ),
      ProjectScreen(
        'assets/projects/discuss/file_sharing.webp',
        'File sharing',
      ),
      ProjectScreen('assets/projects/discuss/attachments.webp', 'Attachments'),
    ],
  ),
  'Hospital Management App' => const ProjectPresentation(
    overview:
        'A patient-care app for appointments, digital prescriptions, medical records, and invoice PDFs.',
    role: 'Flutter Developer',
    platform: 'Mobile',
    integration: 'JSON-RPC',
  ),
  'Fish Marketplace App' => const ProjectPresentation(
    overview:
        'A mobile marketplace for browsing fish products, managing a cart, and completing checkout with delivery and payment options.',
    role: 'Flutter Developer',
    platform: 'Mobile',
    integration: 'REST API',
    screens: [
      ProjectScreen('assets/projects/fish/marketplace.webp', 'Marketplace'),
      ProjectScreen('assets/projects/fish/categories.webp', 'Categories'),
      ProjectScreen(
        'assets/projects/fish/product_details.webp',
        'Product details',
      ),
      ProjectScreen(
        'assets/projects/fish/checkout_items.webp',
        'Checkout items',
      ),
      ProjectScreen(
        'assets/projects/fish/payment_delivery.webp',
        'Payment & delivery',
      ),
      ProjectScreen('assets/projects/fish/order_history.webp', 'Order history'),
    ],
  ),
  _ => ProjectPresentation(overview: project.description),
};

String featureDescription(String feature) => switch (feature) {
  'AI Medicine Assistant' =>
    'Provides AI-powered educational information about medicines, their uses, side effects, and storage.',
  'AI Medicine Scanner' =>
    'Extracts medicine information from packaging images to simplify adding medicines to the inventory.',
  'AI Prescription Scanner' =>
    'Extracts prescription information for user review and medication schedule creation.',
  'Medicine Cabinet' =>
    'Organizes medicines and tracks stock levels, expiry dates, and upcoming expiration alerts.',
  'Medication Reminders' =>
    'Supports scheduled alarms, snoozing, dose confirmation, and medication course management.',
  'Medication Adherence Tracking' =>
    'Tracks recorded doses, medication history, and treatment progress.',
  'Family Health Management' =>
    'Manages individual family profiles, assigned medicines, and personalized medication schedules.',
  'Emergency First Aid' =>
    'Provides searchable emergency categories and step-by-step illustrated first aid guidance.',
  'AI Credit Wallet' =>
    'Manages feature-specific AI credits, rewarded advertisements, usage limits, and transaction history.',
  'Cross-Platform Synchronization' =>
    'Synchronizes user profiles, medicine records, prescriptions, and AI credit balances across Android and Web.',
  'Secure Authentication' =>
    'Implements Firebase Authentication, protected user data, and server-side authorization.',
  'Advertisement Integration' =>
    'Integrates banner and rewarded advertisements with server-side reward verification.',
  'Geofence Check-in/Check-out' =>
    'Location-aware start and end of a work visit.',
  'Background Location Tracking' =>
    'Records movement while field work continues.',
  'Timesheet Generation' => 'Turns recorded activity into work-hour summaries.',
  'History Logging' => 'Keeps a record of previous field activity.',
  'Automatic Location Updates to Backend' =>
    'Sends location updates to the connected service.',
  'Background Location Sync' =>
    'Synchronizes location data during background use.',
  'Attendance' => 'Shows and records attendance activity.',
  'Leave Apply' => 'Lets staff submit leave requests.',
  'Task Assign' => 'Supports work assignment in the field.',
  'Sales & Invoice Management' => 'Records sales and associated invoices.',
  'Purchase Management' => 'Tracks purchased stock and orders.',
  'Inventory & Stock Management' => 'Keeps product quantities organized.',
  'Customer & Due Management' => 'Tracks customers and outstanding balances.',
  'Cash In / Cash Out Tracking' => 'Records incoming and outgoing cash.',
  'Sales & Business Reports' => 'Presents operational and sales summaries.',
  'Barcode / QR Code Scanning' => 'Speeds up product lookup through scanning.',
  'Receipt PDF Generation & Printing' => 'Creates printable receipt documents.',
  'Payment & Due Tracking' => 'Keeps payment and balance records together.',
  'Product & Category Management' => 'Organizes catalog items and categories.',
  'Appointment Scheduling' => 'Coordinates patient appointment times.',
  'Digital Prescriptions' => 'Manages prescriptions in the app.',
  'Medical Records' => 'Makes patient records available in the workflow.',
  'Invoice PDF Generation' => 'Creates invoice documents as PDFs.',
  'PDF Viewing & Sharing' => 'Opens and shares generated documents.',
  'Patient Management' => 'Keeps patient details organized.',
  'Real-time Chat' => 'Exchanges messages as conversations happen.',
  'Channels & Groups' => 'Organizes conversations for teams.',
  'Voice Calling' => 'Supports audio conversations.',
  'Video Calling' => 'Supports face-to-face conversations.',
  'File Sharing' => 'Exchanges files inside conversations.',
  'Image Sharing' => 'Shares images in messages.',
  'Message Reactions' => 'Adds quick responses to messages.',
  'Read Receipts' => 'Shows when messages have been read.',
  'Authentication' => 'Provides account sign-in.',
  'Product Categories' => 'Groups products for easier browsing.',
  'Shopping Cart' => 'Collects items before purchase.',
  'Checkout' => 'Completes the order flow.',
  'Delivery Address' => 'Records where an order should arrive.',
  'Shipping Method' => 'Lets customers choose delivery options.',
  'Payment Options' => 'Presents available payment choices.',
  'Location-based Delivery' => 'Uses location in delivery workflows.',
  _ => 'A confirmed feature of this application.',
};
