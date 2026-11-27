// RUN: mlir-translate -mlir-to-llvmir %s | FileCheck %s

// The `strictfp` attribute of an intrinsic op marks the call it translates to.

// CHECK-LABEL: define float @strictfp_intrinsics(
llvm.func @strictfp_intrinsics(%arg0: f32, %dst: !llvm.ptr, %src: !llvm.ptr, %len: i64) -> f32 attributes {strictfp} {
  // CHECK: call float @llvm.fabs.f32(float %{{.*}}) #[[$STRICT:[0-9]+]]
  %0 = llvm.intr.fabs(%arg0) strictfp : (f32) -> f32
  // CHECK: call void @llvm.memcpy.p0.p0.i64(ptr %{{.*}}, ptr %{{.*}}, i64 %{{.*}}, i1 false) #[[$STRICT]]
  "llvm.intr.memcpy"(%dst, %src, %len) <{isVolatile = false, strictfp}> : (!llvm.ptr, !llvm.ptr, i64) -> ()
  // CHECK: call void @llvm.trap() #[[$STRICT]]
  llvm.intr.trap strictfp
  // CHECK: call float @llvm.fabs.f32(float %{{.*}}){{$}}
  %1 = llvm.intr.fabs(%0) : (f32) -> f32
  llvm.return %1 : f32
}

// Intrinsic ops with hand-written builders.

// CHECK-LABEL: define <4 x float> @strictfp_custom_builders(
llvm.func @strictfp_custom_builders(%ptr: !llvm.ptr, %mask: vector<4xi1>, %m: vector<4xf32>) -> vector<4xf32> attributes {strictfp} {
  // CHECK: call <4 x float> @llvm.masked.load.v4f32.p0(ptr %{{.*}}, <4 x i1> %{{.*}}, <4 x float> poison) #[[$STRICT]]
  %poison = llvm.mlir.poison : vector<4xf32>
  %0 = llvm.intr.masked.load(%ptr, %mask, %poison) <strictfp> : (!llvm.ptr, vector<4xi1>, vector<4xf32>) -> vector<4xf32>
  // CHECK: call <4 x float> @llvm.matrix.multiply.v4f32.v4f32.v4f32(<4 x float> %{{.*}}, <4 x float> %{{.*}}, i32 2, i32 2, i32 2) #[[$STRICT]]
  %1 = llvm.intr.matrix.multiply %0, %m, lhs_rows = 2, lhs_columns = 2, rhs_columns = 2 strictfp : (vector<4xf32>, vector<4xf32>) -> vector<4xf32>
  llvm.return %1 : vector<4xf32>
}

// CHECK: attributes #[[$STRICT]] = { strictfp }
