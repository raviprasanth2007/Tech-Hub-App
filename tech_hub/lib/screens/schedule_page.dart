import 'package:flutter/material.dart';
import 'dart:math';
import 'hub_detail_page.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  final List<String> hubs = const [
    "Center of Physical AI",
    "Academics",
    "Certification",
    "Internship",
    "Placement",
    "Training Hub",
    "Resume Building",
    "Students Interview",
    "Coders Team",
    "Business Process",
    "AI",
    "Creative And Innovation Startup",
    "Mechanical Modeling Survey",
    "Recent Development And Motivation",
    "IEEE",
    "Poster Design",
    "Digital Presence",
    "Communication",
    "Events",
    "Finance",
    "Alumni",
    "Sports",
    "Women Development",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            snap: false,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              centerTitle: true,
              title: _AnimatedTitle(),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      Colors.grey[50]!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 30,
                      right: 20,
                      child: Transform.rotate(
                        angle: pi / 4,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 30,
                      left: 20,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      right: 40,
                      child: _PulsingIcon(),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final hub = hubs[index];
                  return _HubCard(
                    hub: hub,
                    index: index,
                  );
                },
                childCount: hubs.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Text(
                "Tech Hub Schedule",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PulsingIcon extends StatefulWidget {
  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.blue.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Icon(
              Icons.schedule,
              color: Colors.blue.withOpacity(0.8),
              size: 24,
            ),
          ),
        );
      },
    );
  }
}

class _HubCard extends StatefulWidget {
  final String hub;
  final int index;

  const _HubCard({
    required this.hub,
    required this.index,
  });

  @override
  State<_HubCard> createState() => _HubCardState();
}

class _HubCardState extends State<_HubCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + (widget.index * 50)),
    );
    
    _slideAnimation = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    
    // Start animation with delay
    Future.delayed(Duration(milliseconds: 100 + (widget.index * 50)), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getCardColor() {
    final colors = [
      Colors.blue.shade50,
      Colors.green.shade50,
      Colors.purple.shade50,
      Colors.orange.shade50,
      Colors.teal.shade50,
      Colors.indigo.shade50,
      Colors.pink.shade50,
      Colors.cyan.shade50,
      Colors.lime.shade50,
      Colors.amber.shade50,
      Colors.deepOrange.shade50,
      Colors.deepPurple.shade50,
      Colors.lightBlue.shade50,
      Colors.lightGreen.shade50,
      Colors.yellow.shade50,
    ];
    
    return colors[widget.index % colors.length];
  }

  Color _getTextColor() {
    final colors = [
      Colors.blue.shade800,
      Colors.green.shade800,
      Colors.purple.shade800,
      Colors.orange.shade800,
      Colors.teal.shade800,
      Colors.indigo.shade800,
      Colors.pink.shade800,
      Colors.cyan.shade800,
      Colors.lime.shade800,
      Colors.amber.shade800,
      Colors.deepOrange.shade800,
      Colors.deepPurple.shade800,
      Colors.lightBlue.shade800,
      Colors.lightGreen.shade800,
      Colors.yellow.shade800,
    ];
    
    return colors[widget.index % colors.length];
  }

  IconData _getHubIcon() {
    final hub = widget.hub;
    if (hub.contains('AI') || hub.contains('Artificial')) {
      return Icons.smart_toy;
    } else if (hub.contains('Academics') || hub.contains('Certification')) {
      return Icons.school;
    } else if (hub.contains('Internship') || hub.contains('Placement')) {
      return Icons.business_center;
    } else if (hub.contains('Training') || hub.contains('Resume')) {
      return Icons.auto_awesome;
    } else if (hub.contains('Coders') || hub.contains('Code')) {
      return Icons.code;
    } else if (hub.contains('Business') || hub.contains('Finance')) {
      return Icons.monetization_on;
    } else if (hub.contains('Events') || hub.contains('Sports')) {
      return Icons.event;
    } else if (hub.contains('Communication') || hub.contains('Design')) {
      return Icons.design_services;
    } else if (hub.contains('Women') || hub.contains('Alumni')) {
      return Icons.diversity_3;
    } else if (hub.contains('Creative') || hub.contains('Innovation')) {
      return Icons.lightbulb;
    } else if (hub.contains('Mechanical') || hub.contains('Modeling')) {
      return Icons.engineering;
    } else if (hub.contains('Recent') || hub.contains('Development')) {
      return Icons.trending_up;
    } else if (hub.contains('Students') || hub.contains('Interview')) {
      return Icons.person_search;
    } else if (hub.contains('IEEE')) {
      return Icons.memory;
    } else if (hub.contains('Poster')) {
      return Icons.palette;
    } else if (hub.contains('Digital')) {
      return Icons.public;
    } else {
      return Icons.hub;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _getCardColor();
    final textColor = _getTextColor();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: cardColor,
              width: _isHovered ? 2 : 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: textColor.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HubDetailPage(hubName: widget.hub),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Icon
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: cardColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          _getHubIcon(),
                          color: textColor,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Hub Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.hub,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getHubDescription(widget.hub),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Arrow
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.translationValues(
                        _isHovered ? 5 : 0,
                        0,
                        0,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: textColor,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getHubDescription(String hub) {
    if (hub.contains('AI') || hub.contains('Artificial')) {
      return 'AI & Machine Learning Hub';
    } else if (hub.contains('Academics')) {
      return 'Academic Programs';
    } else if (hub.contains('Certification')) {
      return 'Professional Certifications';
    } else if (hub.contains('Internship')) {
      return 'Internship Opportunities';
    } else if (hub.contains('Placement')) {
      return 'Career Placement';
    } else if (hub.contains('Training')) {
      return 'Skill Development';
    } else if (hub.contains('Resume')) {
      return 'Career Counseling';
    } else if (hub.contains('Coders')) {
      return 'Programming Team';
    } else if (hub.contains('Business')) {
      return 'Business Management';
    } else if (hub.contains('Creative')) {
      return 'Innovation Startup';
    } else if (hub.contains('Mechanical')) {
      return 'Modeling & Survey';
    } else if (hub.contains('Recent')) {
      return 'Development & Motivation';
    } else if (hub.contains('IEEE')) {
      return 'Student Branch';
    } else if (hub.contains('Poster')) {
      return 'Visual Communication';
    } else if (hub.contains('Digital')) {
      return 'Digital Marketing';
    } else if (hub.contains('Communication')) {
      return 'Skills Development';
    } else if (hub.contains('Events')) {
      return 'Event Management';
    } else if (hub.contains('Finance')) {
      return 'Financial Planning';
    } else if (hub.contains('Alumni')) {
      return 'Alumni Network';
    } else if (hub.contains('Sports')) {
      return 'Physical Activities';
    } else if (hub.contains('Women')) {
      return 'Empowerment Hub';
    } else if (hub.contains('Students')) {
      return 'Interview Preparation';
    } else {
      return 'Tech Hub Activity';
    }
  }
}