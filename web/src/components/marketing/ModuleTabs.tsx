"use client";

import { Info } from "lucide-react";
import Image from "next/image";
import { useRef, useState, type KeyboardEvent } from "react";
import { SITE_MODULES } from "@/lib/content/modules";
import { cn } from "@/lib/utils";
import { BrowserFrame, PhoneFrame } from "./Frames";

/**
 * The platform's modules as tabs: what each one does, in the client's words,
 * beside a real screen. Nothing moves on its own; the copy is long enough to
 * deserve reading at the visitor's pace.
 */
export function ModuleTabs() {
  const [active, setActive] = useState(0);
  const tabsRef = useRef<Array<HTMLButtonElement | null>>([]);

  const choose = (index: number, focus = false) => {
    setActive(index);
    if (focus) tabsRef.current[index]?.focus();
  };

  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const last = SITE_MODULES.length - 1;
    const next =
      event.key === "ArrowRight" || event.key === "ArrowDown"
        ? active === last ? 0 : active + 1
        : event.key === "ArrowLeft" || event.key === "ArrowUp"
          ? active === 0 ? last : active - 1
          : event.key === "Home"
            ? 0
            : event.key === "End"
              ? last
              : null;
    if (next === null) return;
    event.preventDefault();
    choose(next, true);
  };

  const current = SITE_MODULES[active] ?? SITE_MODULES[0]!;

  return (
    <div className="grid gap-8 lg:grid-cols-[17rem_minmax(0,1fr)] lg:gap-12">
      <div
        role="tablist"
        aria-label="SASA modules"
        aria-orientation="vertical"
        onKeyDown={onKeyDown}
        className="-mx-4 flex gap-1 overflow-x-auto px-4 [scrollbar-width:none] sm:-mx-6 sm:px-6 lg:mx-0 lg:flex-col lg:overflow-visible lg:px-0"
      >
        {SITE_MODULES.map((item, index) => {
          const selected = index === active;
          return (
            <button
              key={item.key}
              ref={(element) => {
                tabsRef.current[index] = element;
              }}
              type="button"
              role="tab"
              id={`module-tab-${item.key}`}
              aria-selected={selected}
              aria-controls="module-panel"
              tabIndex={selected ? 0 : -1}
              onClick={() => choose(index)}
              className={cn(
                "flex shrink-0 items-center gap-3 whitespace-nowrap rounded-xl px-3.5 py-2.5 text-left text-[0.9375rem] font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand-300 lg:whitespace-normal",
                selected ? "bg-surface text-ink-900 shadow-[var(--shadow-raised)] ring-1 ring-hairline" : "text-ink-600 hover:bg-surface-sunken hover:text-ink-900",
              )}
            >
              <span className={cn("font-mono text-xs", selected ? "text-brand-700" : "text-ink-500")}>{String(index + 1).padStart(2, "0")}</span>
              {item.label}
            </button>
          );
        })}
      </div>

      <div id="module-panel" role="tabpanel" aria-labelledby={`module-tab-${current.key}`}>
        <div key={current.key} className="lp-swap">
          <h3 className="text-[1.625rem] font-semibold leading-tight tracking-[-0.03em] text-ink-900 md:text-[2rem]">{current.name}</h3>
          <p className="mt-4 max-w-[52rem] text-[1.0625rem] leading-relaxed text-ink-600">{current.summary}</p>
          {current.note ? (
            <p className="mt-4 flex max-w-[52rem] items-start gap-3 rounded-2xl bg-surface p-4 text-sm leading-relaxed text-ink-700 ring-1 ring-hairline">
              <Info className="mt-0.5 h-4 w-4 shrink-0 text-brand-600" aria-hidden />
              {current.note}
            </p>
          ) : null}

          {current.phone ? (
            <div className="mt-8 flex justify-center rounded-[1.25rem] bg-surface-sunken px-6 py-10 ring-1 ring-hairline">
              <PhoneFrame src={current.screen} alt={`The ${current.label} screen in SASA, on a phone`} className="w-[15rem]" />
            </div>
          ) : (
            <BrowserFrame tone="light" url={`sasacompliance.com/${current.path}`} className="mt-8">
              <div className="relative aspect-[1440/900] w-full bg-surface">
                <Image
                  src={current.screen}
                  alt={`The ${current.label} screen in SASA`}
                  fill
                  sizes="(min-width: 1280px) 860px, 100vw"
                  className="object-cover object-top"
                />
              </div>
            </BrowserFrame>
          )}
        </div>
      </div>
    </div>
  );
}
