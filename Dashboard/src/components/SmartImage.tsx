import React, { useState } from 'react';

interface SmartImageProps {
  src?: string;
  alt: string;
  className?: string;
  fallbackIcon?: string;
  fallbackBg?: string;
  fallbackText?: string;
}

export function SmartImage({
  src,
  alt,
  className = 'w-10 h-10 rounded-xl object-cover',
  fallbackIcon = 'restaurant',
  fallbackBg = 'bg-surface-container text-primary',
  fallbackText,
}: SmartImageProps) {
  const [failed, setFailed] = useState(false);

  if (!src || failed) {
    return (
      <div
        className={`${className} ${fallbackBg} flex items-center justify-center shrink-0 font-label-md select-none`}
        title={alt}
      >
        {fallbackText ? (
          <span>{fallbackText}</span>
        ) : (
          <span className="material-symbols-outlined text-[20px]">{fallbackIcon}</span>
        )}
      </div>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      className={className}
      loading="lazy"
      onError={() => setFailed(true)}
    />
  );
}
