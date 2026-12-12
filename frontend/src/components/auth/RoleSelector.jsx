/**
 * Role selector (segmented control)
 *
 * Props: selectedRole, onChange, roles (array of available roles)
 */
import React from 'react';

const LABELS = { customer: 'Customer', provider: 'Professional', admin: 'Admin' };

export const RoleSelector = ({ selectedRole, onChange, roles }) => (
  <div className="mb-6 grid gap-1 rounded-lg bg-gray-100 p-1" style={{ gridTemplateColumns: `repeat(${roles.length}, minmax(0, 1fr))` }} role="tablist">
    {roles.map((role) => {
      const isSelected = selectedRole === role;
      return (
        <button
          key={role}
          type="button"
          role="tab"
          aria-selected={isSelected}
          onClick={() => onChange(role)}
          className={`rounded-md py-2 text-sm font-medium transition ${
            isSelected ? 'bg-white text-gray-900 shadow-sm' : 'text-gray-600 hover:text-gray-900'
          }`}
        >
          {LABELS[role] || role}
        </button>
      );
    })}
  </div>
);

export default RoleSelector;
