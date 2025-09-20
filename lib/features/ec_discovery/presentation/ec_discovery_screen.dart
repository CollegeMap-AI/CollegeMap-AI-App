import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/services/maps_service.dart';
import '../../../core/services/user_service.dart';

class EcDiscoveryScreen extends ConsumerStatefulWidget {
  const EcDiscoveryScreen({super.key});

  @override
  ConsumerState<EcDiscoveryScreen> createState() => _EcDiscoveryScreenState();
}

class _EcDiscoveryScreenState extends ConsumerState<EcDiscoveryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final MapsService _mapsService = MapsService();
  
  String _selectedCategory = 'All';
  String _searchQuery = '';
  Position? _currentPosition;
  List<Map<String, dynamic>> _nearbyECs = [];
  bool _isLoadingLocation = false;
  bool _isLoadingNearby = false;
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  List<Map<String, dynamic>> _savedECs = [];

  final List<String> _categories = [
    'All',
    'Academic Programs',
    'Arts & Culture',
    'Sports & Fitness',
    'Community Service',
    'Academic Support',
    'Other Opportunities',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final position = await _mapsService.getCurrentLocation();
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
      
      // Load nearby ECs
      _loadNearbyECs();
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _loadNearbyECs() async {
    if (_currentPosition == null) return;

    setState(() {
      _isLoadingNearby = true;
    });

    try {
      final nearbyECs = await _mapsService.searchECOpportunitiesNearby(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
      );

      setState(() {
        _nearbyECs = nearbyECs;
        _isLoadingNearby = false;
        _updateMapMarkers();
      });
    } catch (e) {
      setState(() {
        _isLoadingNearby = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading nearby ECs: ${e.toString()}')),
        );
      }
    }
  }

  void _updateMapMarkers() {
    final markers = <Marker>{};
    
    // Add current location marker
    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    }

    // Add EC markers
    for (int i = 0; i < _nearbyECs.length; i++) {
      final ec = _nearbyECs[i];
      final location = ec['location'] as Map<String, dynamic>;
      
      markers.add(
        Marker(
          markerId: MarkerId('ec_$i'),
          position: LatLng(location['lat'], location['lng']),
          icon: BitmapDescriptor.defaultMarkerWithHue(_getMarkerColor(ec['category'])),
          infoWindow: InfoWindow(
            title: ec['name'],
            snippet: ec['category'],
            onTap: () => _openEcDetail(ec),
          ),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  double _getMarkerColor(String category) {
    switch (category) {
      case 'Academic Programs':
        return BitmapDescriptor.hueBlue;
      case 'Sports & Fitness':
        return BitmapDescriptor.hueGreen;
      case 'Arts & Culture':
        return BitmapDescriptor.hueMagenta;
      case 'Community Service':
        return BitmapDescriptor.hueOrange;
      case 'Academic Support':
        return BitmapDescriptor.hueCyan;
      default:
        return BitmapDescriptor.hueRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EC Discovery'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Recommended'),
            Tab(text: 'Near Me'),
            Tab(text: 'My ECs'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search and filter bar
          _buildSearchAndFilterBar(),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecommendedTab(),
                _buildNearMeTab(),
                _buildMyEcsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEcDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Search bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search extracurriculars...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          
          const SizedBox(height: 12),
          
          // Category filters
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedTab() {
    final recommendations = _getFilteredRecommendations();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: recommendations.length,
      itemBuilder: (context, index) {
        final ec = recommendations[index];
        return _buildEcCard(ec, isRecommended: true);
      },
    );
  }

  Widget _buildNearMeTab() {
    return Column(
      children: [
        // Location status bar
        Container(
          margin: const EdgeInsets.all(16.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: _isLoadingLocation || _currentPosition == null
                ? Theme.of(context).colorScheme.errorContainer
                : Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                _isLoadingLocation
                    ? Icons.location_searching
                    : _currentPosition != null
                        ? Icons.location_on
                        : Icons.location_off,
                color: _isLoadingLocation || _currentPosition == null
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoadingLocation
                          ? 'Finding Your Location...'
                          : _currentPosition != null
                              ? 'ECs Near You'
                              : 'Location Permission Needed',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLoadingLocation
                          ? 'Please wait while we determine your location'
                          : _currentPosition != null
                              ? 'Showing opportunities within 10km of your location'
                              : 'Enable location to find nearby opportunities',
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_currentPosition == null && !_isLoadingLocation)
                ElevatedButton(
                  onPressed: _getCurrentLocation,
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
        
        // Map and list view
        if (_currentPosition != null) ...[
              // Map view toggle and controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Text(
                      'Found ${_nearbyECs.length} opportunities',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _loadNearbyECs,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
              ),

              // Map view with proper scrolling
              Container(
                height: 200,
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: GoogleMap(
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                    initialCameraPosition: CameraPosition(
                      target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      zoom: 13,
                    ),
                    markers: _markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    scrollGesturesEnabled: true,
                    zoomGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    rotateGesturesEnabled: true,
                  ),
                ),
              ),

              const SizedBox(height: 16),
        ],
        
        // Nearby ECs list
        Expanded(
          child: _isLoadingNearby
              ? const Center(child: CircularProgressIndicator())
              : _nearbyECs.isEmpty && _currentPosition != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No ECs Found Nearby',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try expanding your search area or check back later',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _getFilteredNearbyECs().length,
                      itemBuilder: (context, index) {
                        final ec = _getFilteredNearbyECs()[index];
                        return _buildEcCard(ec, showDistance: true, showRating: true);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildMyEcsTab() {
    final myEcs = [..._getMockMyEcs(), ..._savedECs];

    if (myEcs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No ECs Added Yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Start building your profile by adding extracurricular activities',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddEcDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Your First EC'),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: myEcs.length,
      itemBuilder: (context, index) {
        final ec = myEcs[index];
        return _buildEcCard(ec, isMyEc: true);
      },
    );
  }

  Widget _buildEcCard(Map<String, dynamic> ec, {
    bool isRecommended = false,
    bool showDistance = false,
    bool isMyEc = false,
    bool showRating = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _openEcDetail(ec),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // EC icon/image
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(ec['category']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getCategoryIcon(ec['category']),
                      color: _getCategoryColor(ec['category']),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // EC details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ec['name'] as String,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isRecommended)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${ec['match']}% match',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 4),
                        
                        Text(
                          ec['description'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Tags and info
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _buildInfoChip(
                              Icons.category,
                              ec['category'] as String,
                            ),
                            if (ec['timeCommitment'] != null)
                              _buildInfoChip(
                                Icons.schedule,
                                ec['timeCommitment'] as String,
                              ),
                            if (showDistance && ec['location'] != null)
                              _buildInfoChip(
                                Icons.location_on,
                                (ec['location']['name'] as String).length > 15 
                                    ? '${(ec['location']['name'] as String).substring(0, 15)}...'
                                    : ec['location']['name'] as String,
                              ),
                            if (showRating && ec['rating'] != null && ec['rating'] > 0)
                              _buildInfoChip(
                                Icons.star,
                                '${ec['rating'].toStringAsFixed(1)}★',
                              ),
                            if (isMyEc && ec['role'] != null)
                              _buildInfoChip(
                                Icons.person,
                                ec['role'] as String,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              if (isRecommended || showDistance) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _saveEc(ec),
                        icon: const Icon(Icons.bookmark_add, size: 18),
                        label: const Text('Save'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _learnMore(ec),
                        icon: const Icon(Icons.info, size: 18),
                        label: const Text('Learn More'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'academic programs':
        return Colors.blue.shade600;
      case 'arts & culture':
        return Colors.purple.shade600;
      case 'sports & fitness':
        return Colors.green.shade600;
      case 'community service':
        return Colors.orange.shade600;
      case 'academic support':
        return Colors.teal.shade600;
      case 'other opportunities':
        return Colors.indigo.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'academic programs':
        return Icons.school;
      case 'arts & culture':
        return Icons.palette;
      case 'sports & fitness':
        return Icons.sports_soccer;
      case 'community service':
        return Icons.volunteer_activism;
      case 'academic support':
        return Icons.library_books;
      case 'other opportunities':
        return Icons.explore;
      default:
        return Icons.star;
    }
  }

  void _showAddEcDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Extracurricular'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Activity Name',
                hintText: 'e.g., Student Government',
              ),
            ),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Your Role',
                hintText: 'e.g., President, Member',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Add EC logic
            },
            child: const Text('Add EC'),
          ),
        ],
      ),
    );
  }

  void _openEcDetail(Map<String, dynamic> ec) {
    // TODO: Navigate to EC detail page
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${ec['name']}')),
    );
  }

  void _saveEc(Map<String, dynamic> ec) {
    // Check if EC is already saved
    final isAlreadySaved = _savedECs.any((savedEc) => savedEc['name'] == ec['name']);
    
    if (isAlreadySaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${ec['name']} is already in your ECs')),
      );
      return;
    }

    // Add role field for saved ECs
    final savedEc = Map<String, dynamic>.from(ec);
    savedEc['role'] = 'Member'; // Default role
    savedEc['dateAdded'] = DateTime.now().toIso8601String();
    
    setState(() {
      _savedECs.add(savedEc);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${ec['name']} to your ECs'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {
            // Switch to My ECs tab
            setState(() {
              _tabController.animateTo(2);
            });
          },
        ),
      ),
    );
  }

  void _learnMore(Map<String, dynamic> ec) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(ec['category']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(ec['category']),
                      color: _getCategoryColor(ec['category']),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ec['name'] as String,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ec['category'] as String,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: _getCategoryColor(ec['category']),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      Text(
                        'About',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ec['description'] as String,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Details
                      Text(
                        'Details',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      _buildDetailRow(
                        Icons.schedule,
                        'Time Commitment',
                        ec['timeCommitment'] ?? 'Varies',
                      ),
                      
                      if (ec['location'] != null) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          Icons.location_on,
                          'Location',
                          ec['location']['name'] ?? 'Not specified',
                        ),
                      ],
                      
                      if (ec['rating'] != null && ec['rating'] > 0) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          Icons.star,
                          'Rating',
                          '${ec['rating'].toStringAsFixed(1)}/5.0',
                        ),
                      ],
                      
                      const SizedBox(height: 24),
                      
                      // Benefits
                      Text(
                        'Benefits',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      ..._getEcBenefits(ec).map((benefit) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                benefit,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      )),
                      
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _saveEc(ec);
                      },
                      child: const Text('Save EC'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  List<String> _getEcBenefits(Map<String, dynamic> ec) {
    final category = ec['category'] as String;
    final baseBenefits = [
      'Develop leadership skills',
      'Build your college application',
      'Meet like-minded peers',
      'Gain valuable experience',
    ];

    switch (category.toLowerCase()) {
      case 'academic programs':
        return [
          ...baseBenefits,
          'Improve academic performance',
          'Qualify for honor societies',
          'Enhance college readiness',
        ];
      case 'stem & innovation':
        return [
          ...baseBenefits,
          'Develop technical skills',
          'Participate in competitions',
          'Prepare for STEM careers',
        ];
      case 'community service':
        return [
          ...baseBenefits,
          'Make a positive impact',
          'Develop empathy and compassion',
          'Meet volunteer hour requirements',
        ];
      case 'arts & culture':
        return [
          ...baseBenefits,
          'Express creativity',
          'Develop artistic talents',
          'Build a portfolio',
        ];
      case 'sports & recreation':
        return [
          ...baseBenefits,
          'Stay physically active',
          'Learn teamwork',
          'Develop discipline',
        ];
      default:
        return baseBenefits;
    }
  }

  String _inferCategoryFromTypes(List<dynamic> types) {
    if (types.contains('school') || types.contains('university')) {
      return 'Academic Programs';
    } else if (types.contains('library')) {
      return 'Academic Programs';
    } else if (types.contains('gym') || types.contains('stadium')) {
      return 'Sports & Recreation';
    } else if (types.contains('museum') || types.contains('art_gallery')) {
      return 'Arts & Culture';
    } else if (types.contains('community_center')) {
      return 'Community Service';
    } else {
      return 'Community Service';
    }
  }

  int _calculateMatchPercentage(Map<String, dynamic> place) {
    final userData = ref.read(userServiceProvider);
    final userMajor = userData.major.toLowerCase();
    final types = place['types'] as List<dynamic>? ?? [];
    
    int baseMatch = 70;
    
    // Boost match based on major
    if (userMajor.contains('computer science') || userMajor.contains('engineering')) {
      if (types.contains('university') || types.contains('library')) {
        baseMatch += 20;
      }
    } else if (userMajor.contains('arts') || userMajor.contains('english')) {
      if (types.contains('museum') || types.contains('art_gallery') || types.contains('library')) {
        baseMatch += 20;
      }
    } else if (userMajor.contains('medicine') || userMajor.contains('biology')) {
      if (types.contains('hospital') || types.contains('university')) {
        baseMatch += 20;
      }
    }
    
    // Consider rating
    final rating = place['rating']?.toDouble() ?? 0.0;
    if (rating > 4.0) {
      baseMatch += 10;
    } else if (rating > 3.5) {
      baseMatch += 5;
    }
    
    return baseMatch.clamp(50, 95);
  }

  List<Map<String, dynamic>> _getFilteredRecommendations() {
    final recommendations = _getMockRecommendations();
    
    if (_selectedCategory == 'All' && _searchQuery.isEmpty) {
      return recommendations;
    }
    
    return recommendations.where((ec) {
      final matchesCategory = _selectedCategory == 'All' || 
                             ec['category'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
                           ec['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           ec['description'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Map<String, dynamic>> _getFilteredNearbyECs() {
    if (_selectedCategory == 'All' && _searchQuery.isEmpty) {
      return _nearbyECs;
    }
    
    return _nearbyECs.where((ec) {
      final matchesCategory = _selectedCategory == 'All' || 
                             ec['category'] == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
                           ec['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
                           ec['description'].toLowerCase().contains(_searchQuery.toLowerCase());
      
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Map<String, dynamic>> _getMockRecommendations() {
    final userData = ref.read(userServiceProvider);
    final userMajor = userData.major.toLowerCase();
    
    // Base recommendations that apply to all majors
    List<Map<String, dynamic>> baseRecommendations = [
      {
        'name': 'National Honor Society',
        'category': 'Academic Programs',
        'description': 'Prestigious academic organization for high-achieving students. Perfect match for ${userData.targetSchools.isNotEmpty ? userData.targetSchools.first : "top universities"}.',
        'match': 95,
        'timeCommitment': '2-3 hrs/week',
      },
      {
        'name': 'Student Government',
        'category': 'Leadership & Governance',
        'description': 'Lead student body and organize school events while developing leadership skills.',
        'match': 82,
        'timeCommitment': '3-5 hrs/week',
      },
    ];

    // Major-specific recommendations
    List<Map<String, dynamic>> majorSpecificRecommendations = [];
    
    if (userMajor.contains('computer science') || userMajor.contains('engineering')) {
      majorSpecificRecommendations.addAll([
        {
          'name': 'Robotics Club',
          'category': 'STEM & Innovation',
          'description': 'Design, build, and program robots for competitions. Perfect for ${userData.major} majors.',
          'match': 95,
          'timeCommitment': '6-8 hrs/week',
        },
        {
          'name': 'Coding Club',
          'category': 'STEM & Innovation',
          'description': 'Learn programming languages and develop software projects.',
          'match': 92,
          'timeCommitment': '3-5 hrs/week',
        },
        {
          'name': 'Science Olympiad',
          'category': 'STEM & Innovation',
          'description': 'Competitive STEM program with engineering and science challenges.',
          'match': 88,
          'timeCommitment': '6-8 hrs/week',
        },
      ]);
    } else if (userMajor.contains('business') || userMajor.contains('economics')) {
      majorSpecificRecommendations.addAll([
        {
          'name': 'DECA/FBLA',
          'category': 'Career & Vocational',
          'description': 'Business competition club focusing on entrepreneurship and leadership.',
          'match': 94,
          'timeCommitment': '4-6 hrs/week',
        },
        {
          'name': 'Investment Club',
          'category': 'Career & Vocational',
          'description': 'Learn about financial markets and investment strategies.',
          'match': 89,
          'timeCommitment': '2-3 hrs/week',
        },
        {
          'name': 'Debate Team',
          'category': 'Academic Programs',
          'description': 'Develops critical thinking and argumentation skills essential for business.',
          'match': 85,
          'timeCommitment': '4-6 hrs/week',
        },
      ]);
    } else if (userMajor.contains('medicine') || userMajor.contains('biology') || userMajor.contains('pre-med')) {
      majorSpecificRecommendations.addAll([
        {
          'name': 'Health Occupations Students of America (HOSA)',
          'category': 'Career & Vocational',
          'description': 'Medical career preparation with competitive events and volunteer opportunities.',
          'match': 96,
          'timeCommitment': '4-6 hrs/week',
        },
        {
          'name': 'Hospital Volunteer Program',
          'category': 'Community Service',
          'description': 'Gain hands-on experience in healthcare settings.',
          'match': 93,
          'timeCommitment': '3-5 hrs/week',
        },
        {
          'name': 'Science Olympiad',
          'category': 'STEM & Innovation',
          'description': 'Biology and chemistry competitions perfect for pre-med students.',
          'match': 87,
          'timeCommitment': '6-8 hrs/week',
        },
      ]);
    } else if (userMajor.contains('english') || userMajor.contains('literature') || userMajor.contains('communications')) {
      majorSpecificRecommendations.addAll([
        {
          'name': 'School Newspaper',
          'category': 'Arts & Culture',
          'description': 'Develop writing and journalism skills through school publications.',
          'match': 94,
          'timeCommitment': '3-4 hrs/week',
        },
        {
          'name': 'Debate Team',
          'category': 'Academic Programs',
          'description': 'Enhance public speaking and argumentative writing skills.',
          'match': 91,
          'timeCommitment': '4-6 hrs/week',
        },
        {
          'name': 'Drama Club',
          'category': 'Arts & Culture',
          'description': 'Explore performance and creative expression.',
          'match': 85,
          'timeCommitment': '5-7 hrs/week',
        },
      ]);
    } else if (userMajor.contains('psychology') || userMajor.contains('sociology')) {
      majorSpecificRecommendations.addAll([
        {
          'name': 'Peer Counseling',
          'category': 'Community Service',
          'description': 'Support fellow students while gaining psychology experience.',
          'match': 93,
          'timeCommitment': '2-4 hrs/week',
        },
        {
          'name': 'Key Club',
          'category': 'Community Service',
          'description': 'Community service organization focused on helping others.',
          'match': 88,
          'timeCommitment': '3-4 hrs/week',
        },
        {
          'name': 'Model UN',
          'category': 'Academic Programs',
          'description': 'Simulate diplomatic relations and understand international issues.',
          'match': 84,
          'timeCommitment': '4-5 hrs/week',
        },
      ]);
    } else {
      // Default recommendations for other majors
      majorSpecificRecommendations.addAll([
        {
          'name': 'Debate Team',
          'category': 'Academic Programs',
          'description': 'Competitive speech and debate club that develops critical thinking.',
          'match': 87,
          'timeCommitment': '4-6 hrs/week',
        },
        {
          'name': 'Community Theater',
          'category': 'Arts & Culture',
          'description': 'Participate in local theater productions and develop artistic skills.',
          'match': 72,
          'timeCommitment': '5-10 hrs/week',
        },
      ]);
    }

    // Combine base and major-specific recommendations
    List<Map<String, dynamic>> allRecommendations = [...baseRecommendations, ...majorSpecificRecommendations];
    
    // Sort by match percentage (highest first)
    allRecommendations.sort((a, b) => (b['match'] as int).compareTo(a['match'] as int));
    
    return allRecommendations.take(8).toList(); // Return top 8 recommendations
  }

  List<Map<String, dynamic>> _getMockNearbyEcs() {
    return [
      {
        'name': 'Local Food Bank Volunteer',
        'category': 'Community Service',
        'description': 'Help sort and distribute food to families in need',
        'distance': '0.5 mi',
        'timeCommitment': '3-4 hrs/week',
      },
      {
        'name': 'Community Theater',
        'category': 'Arts & Music',
        'description': 'Participate in local theater productions',
        'distance': '1.2 mi',
        'timeCommitment': '5-10 hrs/week',
      },
    ];
  }

  List<Map<String, dynamic>> _getMockMyEcs() {
    // Return empty for demo - user hasn't added any ECs yet
    return [];
  }
}
