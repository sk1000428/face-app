/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
    './src/app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        primary: '#136dec',
        accent: '#50E3C2',
        'background-light': '#f6f7f8',
        'background-dark': '#101822',
        'foreground-light': '#FFFFFF',
        'foreground-dark': '#18222C',
        'text-light': '#333333',
        'text-dark': '#E0E0E0',
        'subtle-text-light': '#555555',
        'subtle-text-dark': '#A0A0A0',
      },
      fontFamily: {
        display: ['Inter', 'sans-serif'],
        heading: ['Poppins', 'sans-serif'],
        body: ['Inter', 'sans-serif'],
      },
      borderRadius: {
        'DEFAULT': '0.5rem',
        'lg': '1rem',
        'xl': '1.5rem',
        'full': '9999px',
      },
      boxShadow: {
        'soft': '0 4px 12px 0 rgba(0, 0, 0, 0.05)',
      },
    },
  },
  plugins: [],
}