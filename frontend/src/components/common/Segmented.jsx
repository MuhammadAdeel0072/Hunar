/**
 * Segmented filter control. options: [{ value, label }]
 */
import React from 'react';

const Segmented = ({ value, onChange, options, className = '' }) => (
  <div className={`segmented max-w-full overflow-x-auto ${className}`} role="tablist">
    {options.map((o) => (
      <button
        key={o.value}
        type="button"
        role="tab"
        aria-selected={value === o.value}
        onClick={() => onChange(o.value)}
        className={`segmented-item ${value === o.value ? 'segmented-item-active' : ''}`}
      >
        {o.label}
      </button>
    ))}
  </div>
);

export default Segmented;
