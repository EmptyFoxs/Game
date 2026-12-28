// Project the vertical silhouette (heel to crown) onto the obstructing
// surface, not just the chest. A wall right behind the boots has negative
// depth and stays intact. The floor and the leading edge remain solid.
float indoor_cut(vec3 p,vec3 eye,vec2 focus) {
	vec2 axis=eye.xz-focus;
	vec2 rel=p.xz-focus;
	float t=dot(rel,axis)/max(dot(axis,axis),.01);
	if(t<=.0 || t>=1.) return 0.;
	vec2 sideways=rel-axis*t;
	float height=p.y-eye.y*t;
	float dy=max(max(-height,height-2.12*(1.-t)),0.);
	float d2=dot(sideways,sideways)+dy*dy;
	return smoothstep(.105,.285,p.y)*(1.-smoothstep(.39,1.45,d2));
}
