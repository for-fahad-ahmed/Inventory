import "../styles/Purchases.css";
import PageHeader from "../components/PageHeader.jsx";
import { useState } from "react";

export default function Purchases() {
  const [isDialogOpen, setIsDialogOpen] = useState(false);
  return (
    <div className="purchases">
      <PageHeader
        title="Purchases"
        subtitle="Browse and manage your purchases"
        actionLabel="Record Purchase"
        onAction={() => setIsDialogOpen(true)}
      >
        {/*<form className="search-form" onSubmit={handleSearch}>*/}
        {/*  <div className="filter-field">*/}
        {/*    <label htmlFor="category">*/}
        {/*      <select id="category" name="category" defaultValue="" disabled={categoriesLoading || categoriesError || categories.length === 0}*/}
        {/*    </label>*/}
        {/*  </div>*/}
        {/*</form>*/}
      </PageHeader>
    </div>
  );
}
