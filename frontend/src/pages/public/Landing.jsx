/**
 * Public landing page for Hunar.
 */
import React from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowRight, BadgeCheck, Hammer, MessageSquare, Paintbrush, PlugZap, Scale, ShieldCheck,
  Snowflake, Sparkles, Star, Truck, Wrench, Zap, Bug, Camera, CheckCircle2,
} from 'lucide-react';
import { Logo } from '../../components/brand/Logo.jsx';
import useAuthStore from '@store/auth/authStore.js';
import { APP_NAME } from '../../config/app.js';
import { formatCurrency } from '../../utils/formatters.js';

const SERVICES = [
  { label: 'Electrician', icon: PlugZap, desc: 'Wiring, fittings and repairs' },
  { label: 'Plumber', icon: Wrench, desc: 'Leaks, pipes and fixtures' },
  { label: 'AC Repair', icon: Snowflake, desc: 'Service, gas refill, installation' },
  { label: 'Cleaning', icon: Sparkles, desc: 'Home and office deep cleaning' },
  { label: 'Carpentry', icon: Hammer, desc: 'Furniture, doors and fittings' },
  { label: 'Painter', icon: Paintbrush, desc: 'Interior and exterior painting' },
  { label: 'Pest Control', icon: Bug, desc: 'Safe, effective treatments' },
  { label: 'CCTV & Security', icon: Camera, desc: 'Cameras and access control' },
  { label: 'Shifting & Moving', icon: Truck, desc: 'Packing and relocation' },
];

const STEPS = [
  { title: 'Describe your job', text: 'Choose a service, add details and a photo, set your budget and location. It takes about a minute.' },
  { title: 'Compare live bids', text: 'Verified professionals nearby send offers in real time. Compare price, rating and arrival time.' },
  { title: 'Book with confidence', text: 'Accept the best offer. Payment is held in escrow and released only when the job is done.' },
];

const FEATURES = [
  { icon: ShieldCheck, title: 'Escrow-protected payments', text: `Your money is held securely by ${APP_NAME} and released to the professional only after you confirm completion.` },
  { icon: BadgeCheck, title: 'Verified professionals', text: 'Professionals submit identity documents that our team reviews before they earn a verified badge.' },
  { icon: Zap, title: 'Real-time bidding', text: 'Watch offers arrive live and choose the one that fits your budget and schedule.' },
  { icon: MessageSquare, title: 'In-app chat', text: 'Coordinate details directly with your professional once a booking is confirmed.' },
  { icon: Star, title: 'Honest reviews', text: 'Ratings come only from customers who completed a booking, so you can trust them.' },
  { icon: Scale, title: 'Fair dispute resolution', text: 'If something goes wrong, raise a dispute and our team will review the case and chat history.' },
];

const SAMPLE_BIDS = [
  { initials: 'AR', name: 'Ali Raza', rating: '4.9', eta: '25 min', price: 2500, best: true },
  { initials: 'SM', name: 'Sana Malik', rating: '4.7', eta: '40 min', price: 2800 },
  { initials: 'UK', name: 'Usman Khan', rating: '4.8', eta: '1 hr', price: 3000 },
];

const Landing = () => {
  const { isAuthenticated, user } = useAuthStore();
  const dashboard = isAuthenticated && user ? `/${user.role}/dashboard` : null;

  return (
    <div className="min-h-screen bg-white text-gray-900">
      {/* Header */}
      <header className="sticky top-0 z-50 border-b border-gray-200/80 bg-white/85 backdrop-blur">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
          <Link to="/" aria-label={`${APP_NAME} home`}><Logo /></Link>
          <nav className="hidden items-center gap-8 text-sm font-medium text-gray-600 md:flex">
            <a href="#services" className="hover:text-gray-900">Services</a>
            <a href="#how-it-works" className="hover:text-gray-900">How it works</a>
            <a href="#professionals" className="hover:text-gray-900">For professionals</a>
          </nav>
          <div className="flex items-center gap-2">
            {dashboard ? (
              <Link to={dashboard} className="btn-primary">Go to dashboard</Link>
            ) : (
              <>
                <Link to="/login" className="btn-ghost">Sign in</Link>
                <Link to="/register" className="btn-primary">Get started</Link>
              </>
            )}
          </div>
        </div>
      </header>

      {/* Hero */}
      <section className="relative overflow-hidden border-b border-gray-200 bg-gray-50">
        <div
          className="pointer-events-none absolute inset-0 opacity-60"
          style={{ backgroundImage: 'radial-gradient(theme(colors.gray.200) 1px, transparent 1px)', backgroundSize: '24px 24px' }}
          aria-hidden="true"
        />
        <div className="relative mx-auto grid max-w-7xl items-center gap-12 px-4 py-16 sm:px-6 sm:py-20 lg:grid-cols-2 lg:px-8 lg:py-28">
          <div className="text-center lg:text-left">
            <span className="inline-flex items-center gap-2 rounded-full border border-brand-200 bg-white px-3 py-1 text-xs font-medium text-brand-700 shadow-sm">
              <span className="h-1.5 w-1.5 rounded-full bg-brand-500" /> Local services marketplace
            </span>
            <h1 className="mt-6 text-4xl font-semibold leading-[1.1] tracking-tight text-gray-900 sm:text-5xl lg:text-[3.5rem]">
              Skilled professionals,<br className="hidden sm:block" /> <span className="text-brand-700">fair prices.</span>
            </h1>
            <p className="mx-auto mt-5 max-w-xl text-base leading-relaxed text-gray-600 sm:text-lg lg:mx-0">
              Post a job in minutes and let verified local professionals compete for it in real time.
              Choose the best offer and pay safely through escrow.
            </p>
            <div className="mt-8 flex flex-col items-center gap-3 sm:flex-row sm:justify-center lg:justify-start">
              <Link to={dashboard || '/register?role=customer'} className="btn-primary w-full px-6 py-3 text-base sm:w-auto">
                Post a job <ArrowRight className="h-4 w-4" />
              </Link>
              <Link to="/register?role=provider" className="btn-secondary w-full px-6 py-3 text-base sm:w-auto">
                Become a professional
              </Link>
            </div>
            <ul className="mt-8 flex flex-wrap justify-center gap-x-6 gap-y-2 text-sm text-gray-600 lg:justify-start">
              {['No fees to post a job', 'Pay only when satisfied', 'Verified professionals'].map((t) => (
                <li key={t} className="flex items-center gap-1.5">
                  <CheckCircle2 className="h-4 w-4 text-brand-600" /> {t}
                </li>
              ))}
            </ul>
          </div>

          {/* Product preview (illustrative example) */}
          <div className="relative mx-auto w-full max-w-md">
            <div className="card overflow-hidden shadow-xl">
              <div className="flex items-start justify-between gap-4 border-b border-gray-200 px-5 py-4">
                <div>
                  <p className="text-xs font-medium text-gray-500">Example job</p>
                  <p className="mt-0.5 font-semibold text-gray-900">Kitchen sink leaking</p>
                  <p className="mt-0.5 text-xs text-gray-500">Plumber · DHA, Lahore</p>
                </div>
                <span className="badge-green">
                  <span className="relative flex h-1.5 w-1.5">
                    <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-brand-400 opacity-75" />
                    <span className="relative inline-flex h-1.5 w-1.5 rounded-full bg-brand-500" />
                  </span>
                  Live bidding
                </span>
              </div>
              <ul className="divide-y divide-gray-100">
                {SAMPLE_BIDS.map((b) => (
                  <li key={b.name} className={`flex items-center justify-between gap-3 px-5 py-3.5 ${b.best ? 'bg-brand-50/60' : ''}`}>
                    <div className="flex items-center gap-3">
                      <span className="flex h-9 w-9 items-center justify-center rounded-full bg-white text-xs font-semibold text-gray-700 ring-1 ring-gray-200">
                        {b.initials}
                      </span>
                      <div>
                        <p className="text-sm font-medium text-gray-900">{b.name}</p>
                        <p className="flex items-center gap-1 text-xs text-gray-500">
                          <Star className="h-3 w-3 fill-amber-400 text-amber-400" /> {b.rating} · arrives in {b.eta}
                        </p>
                      </div>
                    </div>
                    <div className="text-right">
                      <p className="text-sm font-semibold text-gray-900 tabular-nums">{formatCurrency(b.price)}</p>
                      {b.best && <p className="text-[11px] font-medium text-brand-700">Best offer</p>}
                    </div>
                  </li>
                ))}
              </ul>
              <div className="border-t border-gray-200 bg-gray-50 px-5 py-3">
                <div className="flex items-center gap-2 text-xs text-gray-600">
                  <ShieldCheck className="h-4 w-4 text-brand-600" /> Payment held in escrow until the job is complete
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Services */}
      <section id="services" className="scroll-mt-16 py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="max-w-2xl">
            <p className="text-sm font-semibold text-brand-700">Services</p>
            <h2 className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">Help for every job around the house</h2>
            <p className="mt-3 text-gray-600">From a quick repair to a full renovation, find the right professional for the work.</p>
          </div>
          <div className="mt-10 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {SERVICES.map(({ label, icon: Icon, desc }) => (
              <Link
                key={label}
                to={dashboard && user?.role === 'customer' ? '/customer/post-job' : '/register?role=customer'}
                className="group card flex items-center gap-4 p-5 transition hover:border-brand-300 hover:shadow-card-hover"
              >
                <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg bg-brand-50 text-brand-700 ring-1 ring-brand-100">
                  <Icon className="h-5 w-5" />
                </span>
                <div className="min-w-0 flex-1">
                  <p className="font-medium text-gray-900">{label}</p>
                  <p className="truncate text-sm text-gray-500">{desc}</p>
                </div>
                <ArrowRight className="h-4 w-4 text-gray-300 transition group-hover:translate-x-0.5 group-hover:text-brand-600" />
              </Link>
            ))}
          </div>
        </div>
      </section>

      {/* How it works */}
      <section id="how-it-works" className="scroll-mt-16 border-y border-gray-200 bg-gray-50 py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="mx-auto max-w-2xl text-center">
            <p className="text-sm font-semibold text-brand-700">How it works</p>
            <h2 className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">Hire in three simple steps</h2>
          </div>
          <ol className="mt-12 grid gap-6 md:grid-cols-3">
            {STEPS.map((step, i) => (
              <li key={step.title} className="card p-6">
                <span className="flex h-9 w-9 items-center justify-center rounded-full bg-brand-600 text-sm font-semibold text-white">
                  {i + 1}
                </span>
                <h3 className="mt-5 text-lg font-semibold text-gray-900">{step.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-gray-600">{step.text}</p>
              </li>
            ))}
          </ol>
        </div>
      </section>

      {/* Features */}
      <section className="py-16 sm:py-24">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="max-w-2xl">
            <p className="text-sm font-semibold text-brand-700">Why {APP_NAME}</p>
            <h2 className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">Built for trust and speed</h2>
          </div>
          <div className="mt-12 grid gap-x-8 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
            {FEATURES.map(({ icon: Icon, title, text }) => (
              <div key={title}>
                <span className="flex h-10 w-10 items-center justify-center rounded-lg bg-brand-50 text-brand-700 ring-1 ring-brand-100">
                  <Icon className="h-5 w-5" />
                </span>
                <h3 className="mt-4 font-semibold text-gray-900">{title}</h3>
                <p className="mt-1.5 text-sm leading-relaxed text-gray-600">{text}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Professionals CTA */}
      <section id="professionals" className="scroll-mt-16 px-4 pb-16 sm:px-6 sm:pb-24 lg:px-8">
        <div className="relative mx-auto max-w-7xl overflow-hidden rounded-3xl bg-brand-950 px-6 py-12 sm:px-12 sm:py-16">
          <div
            className="pointer-events-none absolute inset-0 opacity-[0.07]"
            style={{ backgroundImage: 'radial-gradient(#fff 1px, transparent 1px)', backgroundSize: '22px 22px' }}
            aria-hidden="true"
          />
          <div className="relative grid items-center gap-8 lg:grid-cols-[1fr_auto]">
            <div className="max-w-2xl">
              <h2 className="text-3xl font-semibold tracking-tight text-white">Grow your business with {APP_NAME}</h2>
              <p className="mt-3 text-brand-100/80">
                Get notified about jobs near you, send competitive bids, chat with customers and receive secure payouts —
                no lead fees, no cold calls.
              </p>
            </div>
            <div className="flex flex-col gap-3 sm:flex-row">
              <Link to="/register?role=provider" className="btn bg-white px-6 py-3 text-brand-800 hover:bg-brand-50">
                Join as a professional <ArrowRight className="h-4 w-4" />
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-gray-200 bg-white">
        <div className="mx-auto flex max-w-7xl flex-col gap-6 px-4 py-10 sm:px-6 md:flex-row md:items-center md:justify-between lg:px-8">
          <div>
            <Logo size="sm" />
            <p className="mt-2 text-sm text-gray-500">Trusted local professionals, fair prices.</p>
          </div>
          <nav className="flex flex-wrap gap-x-6 gap-y-2 text-sm text-gray-600">
            <a href="#services" className="hover:text-gray-900">Services</a>
            <a href="#how-it-works" className="hover:text-gray-900">How it works</a>
            <Link to="/register?role=provider" className="hover:text-gray-900">For professionals</Link>
            <Link to="/login" className="hover:text-gray-900">Sign in</Link>
          </nav>
        </div>
        <div className="border-t border-gray-100">
          <p className="mx-auto max-w-7xl px-4 py-5 text-xs text-gray-500 sm:px-6 lg:px-8">
            © {new Date().getFullYear()} {APP_NAME}. All rights reserved.
          </p>
        </div>
      </footer>
    </div>
  );
};

export default Landing;
