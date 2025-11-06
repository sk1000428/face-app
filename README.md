# FaceTrack Landing Page

A modern, responsive landing page for FaceTrack - an AI-powered attendance tracking system built with Next.js 16 and Tailwind CSS v4.

## Features

- **Modern Design**: Clean, professional design with dark mode support
- **Responsive Layout**: Fully responsive across all device sizes
- **Component-Based Architecture**: Modular React components for easy maintenance
- **TypeScript**: Full TypeScript support for better development experience
- **Tailwind CSS v4**: Latest Tailwind CSS with custom theme configuration
- **Material Icons**: Google Material Symbols for consistent iconography
- **Functional Navigation**: All buttons and links are properly connected
- **Authentication Pages**: Complete signup and login forms with validation
- **Form Handling**: Interactive forms with state management and validation

## Project Structure

```
src/
├── app/
│   ├── login/
│   │   └── page.tsx         # Login page with form
│   ├── signup/
│   │   └── page.tsx         # Signup page with form
│   ├── globals.css          # Global styles and Tailwind configuration
│   ├── layout.tsx           # Root layout with metadata
│   ├── not-found.tsx        # 404 error page
│   └── page.tsx             # Main landing page
└── components/
    ├── Header.tsx           # Navigation header with functional buttons
    ├── Hero.tsx             # Hero section with functional CTAs
    ├── WhyFaceTrack.tsx     # Benefits section (Smart, Secure, Seamless)
    ├── HowItWorks.tsx       # 3-step process explanation
    ├── KeyFeatures.tsx      # Feature grid with icons
    ├── CallToAction.tsx     # Final CTA section with functional button
    └── Footer.tsx           # Footer with links and branding
```

## Getting Started

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Run the development server:**
   ```bash
   npm run dev
   ```

3. **Open your browser:**
   Navigate to [http://localhost:3002](http://localhost:3002)

## Available Routes

- **`/`** - Landing page with hero, features, and call-to-action sections
- **`/signup`** - User registration with form validation
- **`/login`** - User authentication with redirect to dashboard
- **`/dashboard`** - Comprehensive student dashboard with:
  - Attendance overview and statistics
  - Face scanning functionality
  - Subject-wise attendance tracking
  - Alerts and notifications
  - Analytics and insights
  - Profile management
  - Support section
- **`/404`** - Custom error page

## Design System

### Colors
- **Primary**: `#135bec` (Blue)
- **Background Light**: `#f6f6f8`
- **Background Dark**: `#101622`

### Typography
- **Font Family**: Lexend (Google Fonts)
- **Weights**: 400, 500, 700, 900

### Components
- **Header**: Sticky navigation with logo and CTA buttons
- **Hero**: Full-width section with gradient background overlay
- **Feature Cards**: Grid layout with icons and descriptions
- **Process Steps**: Timeline-style layout for the workflow
- **CTA Section**: Highlighted call-to-action with background

## Customization

The design system is configured in `src/app/globals.css` using Tailwind CSS v4's inline theme configuration. You can modify:

- Colors in the `@theme inline` block
- Typography by updating the Google Fonts import
- Component styles by editing individual component files

## Technologies Used

- **Next.js 16**: React framework with App Router
- **React 19**: Latest React version
- **TypeScript**: Type-safe JavaScript
- **Tailwind CSS v4**: Utility-first CSS framework
- **Google Fonts**: Lexend font family
- **Material Symbols**: Google's icon system

## Deployment

This project can be deployed to any platform that supports Next.js:

- **Vercel**: `npm run build` then deploy
- **Netlify**: Configure build command as `npm run build`
- **Other platforms**: Use `npm run build` and serve the `out` directory

## License

This project is created for demonstration purposes.