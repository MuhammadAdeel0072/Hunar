/**
 * Page header + content wrapper used across dashboard pages.
 *
 * Props: title, subtitle, actions (node), children, width ('default'|'narrow'|'wide')
 */
import React from 'react';

export const PageHeader = ({ title, subtitle, actions, icon: Icon }) => (
  <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
    <div className="min-w-0">
      <h1 className="flex items-center gap-2 text-xl sm:text-2xl font-semibold tracking-tight text-gray-900">
        {Icon && <Icon className="h-6 w-6 text-gray-400" />}
        {title}
      </h1>
      {subtitle && <p className="mt-1 text-sm text-gray-500">{subtitle}</p>}
    </div>
    {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
  </div>
);

const WIDTHS = { default: 'max-w-7xl', narrow: 'max-w-4xl', wide: 'max-w-[90rem]' };

const PageWrapper = ({ title, subtitle, actions, icon, children, width = 'default' }) => (
  <div className={`mx-auto w-full ${WIDTHS[width] || WIDTHS.default} px-4 sm:px-6 lg:px-8 py-6 sm:py-8 space-y-6`}>
    {title && <PageHeader title={title} subtitle={subtitle} actions={actions} icon={icon} />}
    {children}
  </div>
);

export default PageWrapper;
