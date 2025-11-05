import { redirect } from 'next/navigation';

export default function DashboardPage() {
  // Redirect to customer dashboard by default.
  // In a real app, you'd check the user's role and redirect accordingly.
  redirect('/customer/dashboard');
}
