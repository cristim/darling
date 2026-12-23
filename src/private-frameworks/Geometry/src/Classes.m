// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	@end

@interface OS_geom_approximate_convex_decomposition_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_convex_decomposition_3d)
@interface OS_geom_approximate_convex_decomposition_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_convex_decomposition_3f)
@interface OS_geom_approximate_convex_decomposition_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_convex_decomposition_opt_3d)
@interface OS_geom_approximate_convex_decomposition_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_convex_decomposition_opt_3f)
@interface OS_geom_approximate_winding_number_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_winding_number_3d)
@interface OS_geom_approximate_winding_number_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_approximate_winding_number_3f)
@interface OS_geom_arap_deformer_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_arap_deformer_3d)
@interface OS_geom_arap_deformer_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_arap_deformer_3f)
@interface OS_geom_bvh_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_2d)
@interface OS_geom_bezier_curve_bvh_2d : OS_geom_bvh_2d {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bezier_curve_bvh_2d)
@interface OS_geom_bvh_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_2f)
@interface OS_geom_bezier_curve_bvh_2f : OS_geom_bvh_2f {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bezier_curve_bvh_2f)
@interface OS_geom_bvh_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_3d)
@interface OS_geom_bvh_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_3f)
@interface OS_geom_bvh_create_opt_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_create_opt_2d)
@interface OS_geom_bvh_create_opt_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_create_opt_2f)
@interface OS_geom_bvh_create_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_create_opt_3d)
@interface OS_geom_bvh_create_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_bvh_create_opt_3f)
@interface OS_geom_collection_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_2d)
@interface OS_geom_collection_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_2f)
@interface OS_geom_collection_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_3d)
@interface OS_geom_collection_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_3f)
@interface OS_geom_collection_4d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_4d)
@interface OS_geom_collection_4f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_4f)
@interface OS_geom_collection_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_d)
@interface OS_geom_collection_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_f)
@interface OS_geom_collection_i : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_i)
@interface OS_geom_collection_i8 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_i8)
@interface OS_geom_collection_u : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_u)
@interface OS_geom_collection_u16 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_u16)
@interface OS_geom_collection_u64 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_collection_u64)
@interface OS_geom_ddg_evaluator_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_ddg_evaluator_3d)
@interface OS_geom_ddg_evaluator_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_ddg_evaluator_3f)
@interface OS_geom_exact_winding_number_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_exact_winding_number_3d)
@interface OS_geom_exact_winding_number_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_exact_winding_number_3f)
@interface OS_geom_inset_evaluator_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_inset_evaluator_2d)
@interface OS_geom_inset_evaluator_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_inset_evaluator_2f)
@interface OS_geom_interpolating_curve_1d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_1d)
@interface OS_geom_interpolating_curve_1f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_1f)
@interface OS_geom_interpolating_curve_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_2d)
@interface OS_geom_interpolating_curve_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_2f)
@interface OS_geom_interpolating_curve_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_3d)
@interface OS_geom_interpolating_curve_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_3f)
@interface OS_geom_interpolating_curve_4d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_4d)
@interface OS_geom_interpolating_curve_4f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_interpolating_curve_4f)
@interface OS_geom_kd_tree_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_2d)
@interface OS_geom_kd_tree_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_2f)
@interface OS_geom_kd_tree_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_3d)
@interface OS_geom_kd_tree_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_3f)
@interface OS_geom_kd_tree_create_opt_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_create_opt_2d)
@interface OS_geom_kd_tree_create_opt_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_create_opt_2f)
@interface OS_geom_kd_tree_create_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_create_opt_3d)
@interface OS_geom_kd_tree_create_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_kd_tree_create_opt_3f)
@interface OS_geom_marching_squares_opt_2d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_marching_squares_opt_2d)
@interface OS_geom_marching_squares_opt_2f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_marching_squares_opt_2f)
@interface OS_geom_octree_create_opt_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_octree_create_opt_d)
@interface OS_geom_octree_create_opt_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_octree_create_opt_f)
@interface OS_geom_octree_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_octree_d)
@interface OS_geom_octree_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_octree_f)
@interface OS_geom_point_cloud_laplacian_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_point_cloud_laplacian_3d)
@interface OS_geom_point_cloud_laplacian_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_point_cloud_laplacian_3f)
@interface OS_geom_point_cloud_laplacian_create_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_point_cloud_laplacian_create_opt_3d)
@interface OS_geom_point_cloud_laplacian_create_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_point_cloud_laplacian_create_opt_3f)
@interface OS_geom_quadtree_create_opt_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_quadtree_create_opt_d)
@interface OS_geom_quadtree_create_opt_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_quadtree_create_opt_f)
@interface OS_geom_quadtree_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_quadtree_d)
@interface OS_geom_quadtree_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_quadtree_f)
@interface OS_geom_refine_triangle_mesh_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_refine_triangle_mesh_opt_3d)
@interface OS_geom_refine_triangle_mesh_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_refine_triangle_mesh_opt_3f)
@interface OS_geom_simplify_triangle_mesh_opt_3d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_simplify_triangle_mesh_opt_3d)
@interface OS_geom_simplify_triangle_mesh_opt_3f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_simplify_triangle_mesh_opt_3f)
@interface OS_geom_sparse_linear_solver_d : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_sparse_linear_solver_d)
@interface OS_geom_sparse_linear_solver_f : NSObject {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_sparse_linear_solver_f)
@interface OS_geom_triangle_mesh_bvh_3d : OS_geom_bvh_3d {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_triangle_mesh_bvh_3d)
@interface OS_geom_triangle_mesh_bvh_3f : OS_geom_bvh_3f {
}
@end
STUBGEN_CLASS_IMPL(OS_geom_triangle_mesh_bvh_3f)
