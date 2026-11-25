type SolaSealProps = {
  className?: string;
};

/**
 * Selo da casa (brand/BRANDING.md §9) + assinatura da marca "Soli Deo Gloria" (§2.1):
 * sempre em latim, sem tradução, abaixo do nome.
 */
export function SolaSeal({ className = "" }: SolaSealProps) {
  return (
    <a
      href="https://solasoftware.com.br"
      target="_blank"
      rel="noopener noreferrer"
      className={`inline-flex shrink-0 flex-col items-center gap-1 whitespace-nowrap text-slate-500 transition hover:text-slate-300 ${className}`}
    >
      <span className="inline-flex items-center gap-1.5 text-[11px]">
        <img
          src="/brand/sola-icone-escuro.webp"
          alt=""
          width={12}
          height={17}
          className="h-[17px] w-auto"
        />
        SolaSoftware
      </span>
      <span
        lang="la"
        className="pl-[0.3em] text-[8px] font-medium uppercase tracking-[0.3em] opacity-70"
      >
        Soli Deo Gloria
      </span>
    </a>
  );
}
