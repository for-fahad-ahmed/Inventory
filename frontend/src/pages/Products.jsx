import { useEffect, useState } from "react";
import { Eye, PackagePlus, Pencil, RotateCcw, Trash2 } from "lucide-react";
import "../styles/Product.css";
import Button from "../components/Button.jsx";
import ProductDialog from "../components/ProductDialog.jsx";
import ActionDropdown from "../components/ActionDropdown.jsx";
import ConfirmationDialog from "../components/ConfirmationDialog.jsx";
import DetailsDialog from "../components/DetailsDialog.jsx";
import Toast from "../components/Toast.jsx";
import { getInventory } from "../api/inventory.js";
import { DeactivateProduct, UpdateProduct } from "../api/products.js";
import DataTable from "../components/DataTable.jsx";
import PageHeader from "../components/PageHeader.jsx";
import Pagination from "../components/Pagination.jsx";
import { getAllCategories } from "../api/categories.js";
import { getAllSuppliers } from "../api/suppliers.js";

export default function Products() {
  const [isDialogOpen, setIsDialogOpen] = useState(false);
  const [viewingProduct, setViewingProduct] = useState(null);
  const [editingProduct, setEditingProduct] = useState(null);
  const [productToToggle, setProductToToggle] = useState(null);
  const [togglingStatus, setTogglingStatus] = useState(false);
  const [toast, setToast] = useState(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const [products, setProducts] = useState([]);

  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [hasMore, setHasMore] = useState(false);

  const [categories, setCategories] = useState([]);
  const [categoriesLoading, setCategoriesLoading] = useState(false);
  const [categoriesError, setCategoriesError] = useState("");

  const [suppliers, setSuppliers] = useState([]);
  const [suppliersLoading, setSuppliersLoading] = useState(false);
  const [suppliersError, setSuppliersError] = useState("");

  const [lowStockOnly, setLowStockOnly] = useState(false);
  const [filters, setFilters] = useState({
    categoryId: null,
    supplierId: null,
    status: "active",
    lowStockOnly: false,
    search: "",
  });

  const handleSearch = (e) => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    const categoryVal = formData.get("category");
    const supplierVal = formData.get("suppliers");
    const statusVal = formData.get("status") || "active";
    const searchVal = formData.get("search") || "";

    setPage(1);
    setFilters({
      categoryId: categoryVal ? Number(categoryVal) : null,
      supplierId: supplierVal ? Number(supplierVal) : null,
      status: statusVal.toString(),
      lowStockOnly,
      search: searchVal.toString(),
    });
  };

  const handleLimitChange = (newLimit) => {
    setLimit(newLimit);
    setPage(1);
  };

  const fetchCategories = async () => {
    try {
      setCategoriesLoading(true);
      setCategoriesError("");

      const data = await getAllCategories();
      setCategories(Array.isArray(data) ? data : []);
    } catch (err) {
      setCategoriesError(err.message || "Failed to load categories");
    } finally {
      setCategoriesLoading(false);
    }
  };

  const fetchSuppliers = async () => {
    try {
      setSuppliersLoading(true);
      setSuppliersError("");

      const data = await getAllSuppliers();
      setSuppliers(Array.isArray(data) ? data : []);
    } catch (err) {
      setSuppliersError(err.message || "Failed to load suppliers");
    } finally {
      setSuppliersLoading(false);
    }
  };

  const fetchData = async () => {
    try {
      setLoading(true);
      setError("");

      const skip = (page - 1) * limit;
      const data = await getInventory(
        limit,
        skip,
        filters.status,
        filters.categoryId,
        filters.supplierId,
        filters.lowStockOnly,
        filters.search,
      );

      const items = Array.isArray(data?.products) ? data.products : [];
      setProducts(items);
      setTotal(data?.total ?? items.length);
      setHasMore(Boolean(data?.has_more));
    } catch (err) {
      setError(err.message || "Something went wrong");
    } finally {
      setLoading(false);
    }
  };
  useEffect(() => {
    const loadDropdownData = async () => {
      await Promise.allSettled([fetchCategories(), fetchSuppliers()]);
    };

    loadDropdownData();
  }, []);

  useEffect(() => {
    fetchData();
  }, [page, limit, filters]);

  const getProductActions = (row) => [
    {
      label: "View Details",
      icon: <Eye size={16} />,
      onClick: () => setViewingProduct(row),
    },
    {
      label: "Edit Product",
      icon: <Pencil size={16} />,
      onClick: () => setEditingProduct(row),
    },
    {
      label: "Adjust Stock",
      icon: <PackagePlus size={16} />,
      disabled: true,
      title: "Coming soon",
      onClick: () => {},
    },
    row.status
      ? {
          label: "Deactivate Product",
          icon: <Trash2 size={16} />,
          divider: true,
          danger: true,
          onClick: () => setProductToToggle(row),
        }
      : {
          label: "Activate Product",
          icon: <RotateCcw size={16} />,
          divider: true,
          success: true,
          onClick: () => setProductToToggle(row),
        },
  ];

  const productColumns = [
    { key: "product_code", label: "Product Code", mono: true },
    {
      key: "name",
      label: "Product Name",
      render: (value, row) => (
        <span className="product-name-cell">
          <span
            className={`status-dot ${
              row.status ? "status-dot--active" : "status-dot--inactive"
            }`}
            title={row.status ? "Active" : "Inactive"}
            aria-label={row.status ? "Active" : "Inactive"}
          />
          <span>{value}</span>
        </span>
      ),
    },
    { key: "description", label: "Description" },
    { key: "quantity_on_hand", label: "Available Stock", align: "right" },
    { key: "minimum_stock_lvl", label: "Minimum Stock", align: "right" },
    { key: "cost_price", label: "Cost Price", align: "right" },
    { key: "selling_price", label: "Selling Price", align: "right" },
    {
      key: "actions",
      label: "Actions",
      align: "center",
      render: (_, row) => <ActionDropdown actions={getProductActions(row)} />,
    },
  ];

  const handleConfirmToggleStatus = async () => {
    if (!productToToggle || togglingStatus) return;

    const isDeactivating = Boolean(productToToggle.status);
    const targetName = productToToggle.name || "Product";

    try {
      setTogglingStatus(true);
      if (isDeactivating) {
        await DeactivateProduct(productToToggle.id);
      } else {
        await UpdateProduct(productToToggle.id, { status: true });
      }

      setProductToToggle(null);
      setToast({
        message: isDeactivating
          ? `Product "${targetName}" deactivated successfully!`
          : `Product "${targetName}" activated successfully!`,
        type: "success",
      });

      const leavesCurrentFilter =
        (isDeactivating && filters.status === "active") ||
        (!isDeactivating && filters.status === "inactive");

      if (leavesCurrentFilter && products.length === 1 && page > 1) {
        setPage((prev) => prev - 1);
      } else {
        fetchData();
      }
    } catch (err) {
      setProductToToggle(null);
      setToast({
        message:
          err.message ||
          (isDeactivating
            ? "Failed to deactivate product"
            : "Failed to activate product"),
        type: "error",
      });
    } finally {
      setTogglingStatus(false);
    }
  };

  const formatDateTime = (value) => {
    if (!value) return "—";
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return "—";
    return date.toLocaleString(undefined, {
      year: "numeric",
      month: "short",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  const formattedProducts = products.map((item, index) => ({
    id: item.product_id ?? item.product?.id ?? index,
    product_code: item.product?.product_code,
    name: item.product?.name,
    description: item.product?.description || "—",
    raw_description: item.product?.description ?? "",
    category_id: item.product?.category_id,
    supplier_id: item.product?.supplier_id,
    status: item.product?.status ?? true,
    created_at: formatDateTime(item.product?.created_at),
    updated_at: formatDateTime(item.updated_at),
    quantity_on_hand: item.quantity_on_hand,
    minimum_stock_lvl: item.product?.minimum_stock_lvl,
    cost_price: Number(item.product?.cost_price ?? 0).toFixed(2),
    selling_price: Number(item.product?.selling_price ?? 0).toFixed(2),
  }));

  const getCategoryName = (categoryId) => {
    if (categoryId === null || categoryId === undefined) return "—";
    const match = categories.find((cat) => cat.id === Number(categoryId));
    return match ? match.name : `Category #${categoryId}`;
  };

  const getSupplierName = (supplierId) => {
    if (supplierId === null || supplierId === undefined) return "—";
    const match = suppliers.find((sup) => sup.id === Number(supplierId));
    return match ? match.name : `Supplier #${supplierId}`;
  };

  const viewingProductFields = viewingProduct
    ? [
        {
          label: "Product Code",
          value: viewingProduct.product_code,
          mono: true,
        },
        {
          label: "Product Name",
          value: viewingProduct.name,
        },
        {
          label: "Category",
          value: getCategoryName(viewingProduct.category_id),
        },
        {
          label: "Supplier",
          value: getSupplierName(viewingProduct.supplier_id),
        },
        {
          label: "Available Stock",
          value: viewingProduct.quantity_on_hand,
          mono: true,
          variant:
            viewingProduct.quantity_on_hand <= viewingProduct.minimum_stock_lvl
              ? "danger"
              : undefined,
        },
        {
          label: "Minimum Stock Level",
          value: viewingProduct.minimum_stock_lvl,
          mono: true,
        },
        {
          label: "Cost Price",
          value: viewingProduct.cost_price,
          mono: true,
        },
        {
          label: "Selling Price",
          value: viewingProduct.selling_price,
          mono: true,
        },
        {
          label: "Created At",
          value: viewingProduct.created_at,
          mono: true,
        },
        {
          label: "Last Stock Update",
          value: viewingProduct.updated_at,
          mono: true,
        },
        {
          label: "Description",
          value: viewingProduct.description,
          fullWidth: true,
        },
      ]
    : [];

  let content;

  if (loading) {
    content = <p>Loading...</p>;
  } else if (error) {
    content = <p className="error">{error}</p>;
  } else if (products.length === 0) {
    content = <p>No products found</p>;
  } else {
    content = <DataTable columns={productColumns} data={formattedProducts} />;
  }

  const handleProductCreated = (newProduct) => {
    setToast({
      message: `Product "${newProduct?.name || "Item"}" created successfully!`,
      type: "success",
    });
    fetchData();
  };

  const handleProductUpdated = (updatedProduct) => {
    setToast({
      message: `Product "${updatedProduct?.name || "Item"}" updated successfully!`,
      type: "success",
    });
    fetchData();
  };

  const handleCloseProductDialog = () => {
    setIsDialogOpen(false);
    setEditingProduct(null);
  };

  let categoryOptions;

  if (categoriesLoading) {
    categoryOptions = <option value="">Loading categories...</option>;
  } else if (categoriesError) {
    categoryOptions = <option value="">Failed to load categories</option>;
  } else if (categories.length === 0) {
    categoryOptions = <option value="">No categories available</option>;
  } else {
    categoryOptions = (
      <>
        <option value="">All categories</option>

        {categories.map((category) => (
          <option key={category.id} value={category.id}>
            {category.name}
          </option>
        ))}
      </>
    );
  }

  let supplierOptions;

  if (suppliersLoading) {
    supplierOptions = <option value="">Loading suppliers...</option>;
  } else if (suppliersError) {
    supplierOptions = <option value="">Failed to load suppliers</option>;
  } else if (suppliers.length === 0) {
    supplierOptions = <option value="">No suppliers available</option>;
  } else {
    supplierOptions = (
      <>
        <option value="">All suppliers</option>

        {suppliers.map((supplier) => (
          <option key={supplier.id} value={supplier.id}>
            {supplier.name}
          </option>
        ))}
      </>
    );
  }

  return (
    <div className="products">
      {toast && (
        <Toast
          message={toast.message}
          type={toast.type}
          onClose={() => setToast(null)}
        />
      )}

      <PageHeader
        title="Products"
        subtitle="Browse and manage your product catalog"
        actionLabel="+ Add Product"
        onAction={() => setIsDialogOpen(true)}
      >
        <form className="search-form" onSubmit={handleSearch}>
          <div className="filter-field">
            <label htmlFor="category">Category</label>
            <select
              id="category"
              name="category"
              defaultValue=""
              disabled={
                categoriesLoading ||
                !!categoriesError ||
                categories.length === 0
              }
            >
              {categoryOptions}
            </select>
          </div>

          <div className="filter-field">
            <label htmlFor="suppliers">Supplier</label>
            <select
              id="suppliers"
              name="suppliers"
              defaultValue=""
              disabled={
                suppliersLoading || !!suppliersError || suppliers.length === 0
              }
            >
              {supplierOptions}
            </select>
          </div>

          <div className="filter-field">
            <label htmlFor="status">Status</label>
            <select id="status" name="status" defaultValue="active">
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="all">All</option>
            </select>
          </div>

          <div className="filter-toggles">
            <label className="checkbox-filter">
              <input
                type="checkbox"
                checked={lowStockOnly}
                onChange={(e) => setLowStockOnly(e.target.checked)}
              />
              <span>Low Stock</span>
            </label>
          </div>

          <div className="search-input-group">
            <input
              type="text"
              name="search"
              placeholder="Search products..."
              aria-label="Search"
            />
            <Button type="submit" variant="secondary">
              Search
            </Button>
          </div>
        </form>
      </PageHeader>

      <ProductDialog
        isOpen={isDialogOpen || Boolean(editingProduct)}
        product={editingProduct}
        onClose={handleCloseProductDialog}
        onProductCreated={handleProductCreated}
        onProductUpdated={handleProductUpdated}
      />

      <DetailsDialog
        isOpen={Boolean(viewingProduct)}
        onClose={() => setViewingProduct(null)}
        title="Product Details"
        subtitle={
          viewingProduct
            ? `Full catalog & inventory information for ${viewingProduct.name}.`
            : ""
        }
        badge={
          viewingProduct
            ? {
                label: viewingProduct.status ? "Active" : "Inactive",
                variant: viewingProduct.status ? "success" : "danger",
              }
            : null
        }
        fields={viewingProductFields}
        editLabel="Edit Product"
        onEdit={() => {
          const target = viewingProduct;
          setViewingProduct(null);
          setEditingProduct(target);
        }}
      />

      <ConfirmationDialog
        isOpen={Boolean(productToToggle)}
        title={
          productToToggle?.status ? "Deactivate Product" : "Activate Product"
        }
        message={
          productToToggle?.status
            ? `Are you sure you want to deactivate "${productToToggle?.name || "this product"}"? It will be hidden from active inventory.`
            : `Are you sure you want to activate "${productToToggle?.name || "this product"}"? It will be restored to active inventory.`
        }
        confirmLabel={productToToggle?.status ? "Deactivate" : "Activate"}
        loadingLabel={
          productToToggle?.status ? "Deactivating..." : "Activating..."
        }
        variant={productToToggle?.status ? "danger" : "success"}
        isLoading={togglingStatus}
        onConfirm={handleConfirmToggleStatus}
        onCancel={() => setProductToToggle(null)}
      />

      <div className="products-table-container">
        <div className="table-scroll-wrapper">{content}</div>

        {!loading && !error && products.length > 0 && (
          <Pagination
            page={page}
            limit={limit}
            total={total}
            currentCount={products.length}
            hasMore={hasMore}
            onPageChange={setPage}
            onLimitChange={handleLimitChange}
            itemLabel="products"
            disabled={loading}
          />
        )}
      </div>
    </div>
  );
}
