import "../styles/DetailsDialog.css";
import Dialog from "./Dialog.jsx";
import Button from "./Button.jsx";

export default function DetailsDialog({
  isOpen,
  onClose,
  title = "Details",
  subtitle,
  badge,
  fields = [],
  onEdit,
  editLabel = "Edit",
  children,
}) {
  return (
    <Dialog isOpen={isOpen} onClose={onClose} title={title} subtitle={subtitle}>
      <div className="details-dialog-body">
        {badge?.label && (
          <div className="details-badge-row">
            <span
              className={`details-status-badge badge-${badge.variant || "neutral"}`}
            >
              {badge.label}
            </span>
          </div>
        )}

        {fields.length > 0 && (
          <dl className="details-grid">
            {fields.map((field) => {
              const displayValue =
                field.value === null ||
                field.value === undefined ||
                field.value === ""
                  ? "—"
                  : field.value;

              const itemClass = [
                "details-item",
                field.fullWidth ? "full-width" : "",
              ]
                .filter(Boolean)
                .join(" ");

              const valueClass = [
                "details-value",
                field.mono ? "mono-text" : "",
                field.variant ? `text-${field.variant}` : "",
              ]
                .filter(Boolean)
                .join(" ");

              return (
                <div key={field.label} className={itemClass}>
                  <dt className="details-label">{field.label}</dt>
                  <dd className={valueClass}>{displayValue}</dd>
                </div>
              );
            })}
          </dl>
        )}

        {children && <div className="details-extra">{children}</div>}

        <div className="details-actions">
          <Button type="button" variant="secondary" onClick={onClose}>
            Close
          </Button>

          {onEdit && (
            <Button type="button" variant="primary" onClick={onEdit}>
              {editLabel}
            </Button>
          )}
        </div>
      </div>
    </Dialog>
  );
}
