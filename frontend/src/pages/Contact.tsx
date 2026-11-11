import { useState } from 'react';
import { Mail, MapPin, Send, CheckCircle2, MessageSquare } from 'lucide-react';
import mahindraLogo from '../assets/mahindra_logo.png';

export default function Contact() {
  const [submitted, setSubmitted] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    affiliation: '',
    subject: '',
    message: '',
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitted(true);
  };

  return (
    <div className="flex flex-col gap-10 max-w-5xl mx-auto py-8 px-4 text-slate-800">
      
      {/* ── Institutional Header ─────────────────────────────────────────── */}
      <div className="bg-white border border-slate-200 rounded-lg p-6 sm:p-8 shadow-xs flex flex-col gap-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-100 pb-6">
          <img 
            src={mahindraLogo} 
            alt="Mahindra University Centre for Life Sciences" 
            className="h-14 sm:h-16 w-auto object-contain self-start" 
          />
          <div className="inline-flex items-center gap-2 px-3 py-1 bg-blue-50 border border-blue-200 text-[var(--color-primary)] rounded-full text-xs font-semibold self-start sm:self-auto">
            <span className="w-2 h-2 rounded-full bg-[var(--color-primary)] animate-pulse" />
            Centre for Life Sciences
          </div>
        </div>

        <div>
          <h1 className="text-3xl font-extrabold text-slate-900 tracking-tight">Contact &amp; People</h1>
          <p className="text-base text-slate-600 mt-2 leading-relaxed">
            Have questions, feedback, collaborative proposals, or data inquiries regarding <strong>ToxINsight</strong>?
            Get in touch with the development and research team at the Centre for Life Sciences, Mahindra University.
          </p>
        </div>
      </div>

      {/* ── Main Details Grid (from Image 3) ──────────────────────────────── */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
        
        {/* People Card (Image 3) */}
        <div className="bg-white border border-slate-200 rounded-lg p-6 shadow-xs flex flex-col gap-5">
          <div className="flex items-center gap-2 border-b border-slate-100 pb-3">
            <div className="w-1.5 h-5 bg-[var(--color-primary)] rounded-full" />
            <h2 className="text-lg font-bold text-slate-900">People</h2>
          </div>

          <div className="flex flex-col gap-5 text-sm">
            <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 flex flex-col gap-1">
              <span className="font-bold text-slate-900 text-base">Bipin Singh</span>
              <p className="text-xs text-slate-600 font-medium">Associate Professor</p>
              <p className="text-xs text-slate-500">Centre for Life Sciences, Mahindra University</p>
              <a 
                href="mailto:bipin.singh@mahindrauniversity.edu.in" 
                className="inline-flex items-center gap-1.5 text-xs text-[var(--color-primary)] hover:underline mt-2 font-medium"
              >
                <Mail className="w-3.5 h-3.5" /> bipin.singh@mahindrauniversity.edu.in
              </a>
            </div>

            <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 flex flex-col gap-1">
              <span className="font-bold text-slate-900 text-base">Aayushi Gupta</span>
              <p className="text-xs text-slate-600 font-medium">PhD Candidate</p>
              <p className="text-xs text-slate-500">Centre for Life Sciences, Mahindra University</p>
            </div>

            <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 flex flex-col gap-1">
              <span className="font-bold text-slate-900 text-base">Lalith Krishna</span>
              <p className="text-xs text-slate-600 font-medium">Final Year Student</p>
              <p className="text-xs text-slate-500">B.Tech Computational Biology, Mahindra University</p>
            </div>
          </div>
        </div>

        {/* Contact & Location Card (Image 3) */}
        <div className="bg-white border border-slate-200 rounded-lg p-6 shadow-xs flex flex-col gap-5">
          <div className="flex items-center gap-2 border-b border-slate-100 pb-3">
            <div className="w-1.5 h-5 bg-[var(--color-primary)] rounded-full" />
            <h2 className="text-lg font-bold text-slate-900">Contact &amp; Location</h2>
          </div>

          <div className="flex flex-col gap-5">
            <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 flex flex-col gap-2">
              <span className="text-xs font-bold text-slate-700 uppercase tracking-wider">
                Direct Inquiries
              </span>
              <div className="flex items-center gap-3">
                <div className="w-9 h-9 rounded-full bg-blue-100 text-[var(--color-primary)] flex items-center justify-center shrink-0">
                  <Mail className="w-4 h-4" />
                </div>
                <div>
                  <a 
                    href="mailto:toxnsight@gmail.com" 
                    className="font-bold text-base text-[var(--color-primary)] hover:underline"
                  >
                    toxnsight@gmail.com
                  </a>
                </div>
              </div>
            </div>

            <div className="bg-slate-50 border border-slate-200 rounded-lg p-4 flex flex-col gap-2">
              <span className="text-xs font-bold text-slate-700 uppercase tracking-wider">
                Centre Address
              </span>
              <div className="flex items-start gap-3">
                <div className="w-9 h-9 rounded-full bg-slate-200 text-slate-700 flex items-center justify-center shrink-0 mt-0.5">
                  <MapPin className="w-4 h-4" />
                </div>
                <address className="not-italic text-xs text-slate-700 leading-relaxed">
                  <strong className="text-slate-900 text-sm block">Centre for Life Sciences</strong>
                  Mahindra University<br />
                  Survey No: 62/1A, Bahadurpally<br />
                  Jeedimetla, Hyderabad – 500043<br />
                  Telangana, India
                </address>
              </div>
            </div>
          </div>
        </div>

      </div>

      {/* ── Feedback / Inquiry Form ───────────────────────────────────────── */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 sm:p-8 shadow-xs flex flex-col gap-5">
        <div className="flex items-center gap-2 border-b border-slate-100 pb-3">
          <MessageSquare className="w-5 h-5 text-[var(--color-primary)]" />
          <h2 className="text-lg font-bold text-slate-900">Send an Inquiry or Feedback</h2>
        </div>

        {submitted ? (
          <div className="p-6 bg-emerald-50 border border-emerald-200 rounded-lg flex items-center gap-3 text-emerald-800">
            <CheckCircle2 className="w-6 h-6 text-emerald-600 shrink-0" />
            <div>
              <p className="font-bold text-sm">Thank you for your feedback!</p>
              <p className="text-xs text-emerald-700 mt-0.5">
                We have received your message and will review it shortly. You can also reach us directly at{' '}
                <a href="mailto:toxnsight@gmail.com" className="underline font-semibold">toxnsight@gmail.com</a>.
              </p>
            </div>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold text-slate-700 uppercase mb-1">Your Name *</label>
              <input
                type="text"
                required
                value={formData.name}
                onChange={e => setFormData({ ...formData, name: e.target.value })}
                placeholder="Dr. Jane Doe"
                className="w-full px-3 py-2 border border-slate-300 rounded text-sm focus:border-[var(--color-primary)] outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-bold text-slate-700 uppercase mb-1">Email Address *</label>
              <input
                type="email"
                required
                value={formData.email}
                onChange={e => setFormData({ ...formData, email: e.target.value })}
                placeholder="jane.doe@university.edu"
                className="w-full px-3 py-2 border border-slate-300 rounded text-sm focus:border-[var(--color-primary)] outline-none"
              />
            </div>
            <div className="sm:col-span-2">
              <label className="block text-xs font-bold text-slate-700 uppercase mb-1">Subject</label>
              <input
                type="text"
                value={formData.subject}
                onChange={e => setFormData({ ...formData, subject: e.target.value })}
                placeholder="Question about toxin 3D structures / Data curation proposal"
                className="w-full px-3 py-2 border border-slate-300 rounded text-sm focus:border-[var(--color-primary)] outline-none"
              />
            </div>
            <div className="sm:col-span-2">
              <label className="block text-xs font-bold text-slate-700 uppercase mb-1">Message *</label>
              <textarea
                required
                rows={4}
                value={formData.message}
                onChange={e => setFormData({ ...formData, message: e.target.value })}
                placeholder="Please describe your question, feedback, or requested feature…"
                className="w-full px-3 py-2 border border-slate-300 rounded text-sm focus:border-[var(--color-primary)] outline-none"
              />
            </div>
            <div className="sm:col-span-2 flex justify-end">
              <button
                type="submit"
                className="inline-flex items-center gap-2 px-6 py-2.5 bg-[var(--color-primary)] hover:bg-[var(--color-primary-dark)] text-white font-bold text-sm rounded shadow-xs transition-colors"
              >
                <Send className="w-4 h-4" /> Send Message
              </button>
            </div>
          </form>
        )}
      </section>

    </div>
  );
}
