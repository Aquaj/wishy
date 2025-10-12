# ROADMAP

Product roadmap for Wishy organized by version milestones.

## Version 1 (0.1.0) - Core Features

**Goal**: Deliver core wishlist functionality with anonymous access.

### Functionality
- **Wishlist CRUD**: Create, read, update, delete wishlists
- **Item CRUD**: Add, edit, remove items within wishlists
- **Sharing**: Share wishlists via unique, unguessable URLs
- **Anonymous Access**: Anyone can create and view wishlists without accounts
- **Password Protection**: Optional password for viewing wishlists
- **Ownership Tokens**: Secret tokens for managing wishlists
- **Claims System**: Mark items as purchased/claimed with name and note
- **Claim Management**: Edit or remove your own claims

### Style
- Simple, clean UI with basic CSS styling
- Functional but minimal design

### GitHub Issues
- #5: Wishlist model
- #6: Item model
- #7: Claim model
- #8: Wishlist creation
- #9: Wishlist viewing
- #10: Wishlist editing
- #11: Item CRUD
- #13: Claim creation
- #14: Claim editing

## Version 2 (0.2.0) - UI/Flows Polish

**Goal**: Professional design and user experience.

### Style
- Responsive design for mobile and desktop
- Fully developed SCSS styling with BEM methodology
- Professional homepage and navigation
- Polished forms and interactions
- Consistent visual design
- Improved mobile UX

### GitHub Issues
- #16: Homepage and navigation
- #17: SCSS styling with BEM

## Version 3 (0.3.0) - User Accounts

**Goal**: Add user accounts and wishlist ownership.

### Functionality
- **User Authentication**: Sign up, log in, log out (Rails 8 authentication)
- **Wishlist Ownership**: Claim anonymous wishlists via ownership token
- **User Dashboard**: View and manage owned wishlists
- **Account Management**: Edit profile, change password

### GitHub Issues
- #4: Rails 8 authentication
- #12: Wishlist claiming for authenticated users

## Post-MVP (Future Versions)

Features deferred until after Version 3:

- **Real-time Updates**: Turbo Streams for live claim updates
- **Email Notifications**: Notify owners when items are claimed
- **Multiple Wishlists**: Users can create multiple wishlists
- **Advanced Security**: Rate limiting, security hardening
- **Production Features**: Monitoring, logging, backups
- **Categories/Tags**: Organize items with categories
- **Item Images**: Upload or link item images
- **Social Sharing**: Share to social media platforms
