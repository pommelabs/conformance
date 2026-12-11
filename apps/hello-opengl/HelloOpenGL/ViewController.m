#define GLES_SILENCE_DEPRECATION 1
#import "ViewController.h"
#import <GLKit/GLKit.h>
#import <OpenGLES/ES1/glext.h>
#import <OpenGLES/ES2/glext.h>

// Each panel draws one still frame, so screenshots can be compared.

#pragma mark - OpenGL ES 1.1 into a CAEAGLLayer

// A checkerboard, 8 x 8 texels of RGBA.
static void Checkerboard(GLubyte *pixels, GLubyte r, GLubyte g, GLubyte b) {
    for (int y = 0; y < 8; y++) {
        for (int x = 0; x < 8; x++) {
            GLubyte *p = pixels + (y * 8 + x) * 4;
            BOOL on = (x + y) % 2 == 0;
            p[0] = on ? r : 255;
            p[1] = on ? g : 255;
            p[2] = on ? b : 255;
            p[3] = 255;
        }
    }
}

@interface ES1View : UIView
@end

@implementation ES1View {
    EAGLContext *_context;
    GLuint _framebuffer, _colorbuffer;
    GLuint _texture;
}

+ (Class)layerClass {
    return [CAEAGLLayer class];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (_context == nil) {
        _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES1];
        self.contentScaleFactor = UIScreen.mainScreen.scale;
        CAEAGLLayer *layer = (CAEAGLLayer *)self.layer;
        layer.opaque = YES;
        layer.drawableProperties = @{kEAGLDrawablePropertyRetainedBacking: @NO,
                                     kEAGLDrawablePropertyColorFormat: kEAGLColorFormatRGBA8};
    }
    [EAGLContext setCurrentContext:_context];
    if (_framebuffer == 0) {
        glGenFramebuffersOES(1, &_framebuffer);
        glGenRenderbuffersOES(1, &_colorbuffer);
        glGenTextures(1, &_texture);
        glBindTexture(GL_TEXTURE_2D, _texture);
        GLubyte pixels[8 * 8 * 4];
        Checkerboard(pixels, 40, 120, 220);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, 8, 8, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    }
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, _framebuffer);
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, _colorbuffer);
    [_context renderbufferStorage:GL_RENDERBUFFER_OES fromDrawable:(CAEAGLLayer *)self.layer];
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_COLOR_ATTACHMENT0_OES,
                                 GL_RENDERBUFFER_OES, _colorbuffer);
    GLint width, height;
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_WIDTH_OES, &width);
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_HEIGHT_OES, &height);
    [self drawWidth:width height:height];
}

- (void)drawWidth:(GLint)width height:(GLint)height {
    glViewport(0, 0, width, height);
    glClearColor(0.10f, 0.12f, 0.20f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);

    float aspect = (float)width / (float)height;
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    glOrthof(-aspect, aspect, -1, 1, -1, 1);
    glMatrixMode(GL_MODELVIEW);
    glLoadIdentity();

    // A triangle with a colour at each corner, turned 15 degrees.
    static const GLfloat triangle[] = {0.0f, 0.8f, -0.7f, -0.6f, 0.7f, -0.6f};
    static const GLubyte colors[] = {255, 60, 60, 255, 60, 220, 60, 255, 60, 100, 255, 255};
    glPushMatrix();
    glTranslatef(-aspect / 2, 0, 0);
    glRotatef(15, 0, 0, 1);
    glEnableClientState(GL_VERTEX_ARRAY);
    glEnableClientState(GL_COLOR_ARRAY);
    glVertexPointer(2, GL_FLOAT, 0, triangle);
    glColorPointer(4, GL_UNSIGNED_BYTE, 0, colors);
    glDrawArrays(GL_TRIANGLES, 0, 3);
    glDisableClientState(GL_COLOR_ARRAY);
    glPopMatrix();

    // A textured square, tinted by the current colour (GL_MODULATE),
    // drawn as a fan with half-transparent blending over a stripe.
    static const GLfloat stripe[] = {0.0f, -0.15f, 0.0f, 0.15f, 2.0f, -0.15f, 2.0f, 0.15f};
    glColor4f(1.0f, 0.85f, 0.2f, 1.0f);
    glVertexPointer(2, GL_FLOAT, 0, stripe);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);

    static const GLfloat square[] = {-0.6f, -0.6f, 0.6f, -0.6f, 0.6f, 0.6f, -0.6f, 0.6f};
    static const GLfloat uv[] = {0, 0, 1, 0, 1, 1, 0, 1};
    glPushMatrix();
    glTranslatef(aspect / 2, 0, 0);
    glEnable(GL_TEXTURE_2D);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glEnableClientState(GL_TEXTURE_COORD_ARRAY);
    glTexCoordPointer(2, GL_FLOAT, 0, uv);
    glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_MODULATE);
    glColor4f(1.0f, 1.0f, 1.0f, 0.8f);
    glVertexPointer(2, GL_FLOAT, 0, square);
    glDrawArrays(GL_TRIANGLE_FAN, 0, 4);
    glDisableClientState(GL_TEXTURE_COORD_ARRAY);
    glDisable(GL_TEXTURE_2D);
    glDisable(GL_BLEND);

    // Points along the bottom.
    static const GLfloat points[] = {-0.5f, -0.85f, -0.25f, -0.85f, 0.0f, -0.85f, 0.25f, -0.85f, 0.5f, -0.85f};
    glColor4f(1.0f, 1.0f, 1.0f, 1.0f);
    glPointSize(6.0f * (GLfloat)self.contentScaleFactor);
    glVertexPointer(2, GL_FLOAT, 0, points);
    glDrawArrays(GL_POINTS, 0, 5);

    // A point sprite above the square, textured with the checker.
    static const GLfloat sprite[] = {0.0f, 0.8f};
    glEnable(GL_TEXTURE_2D);
    glEnable(GL_POINT_SPRITE_OES);
    glTexEnvi(GL_POINT_SPRITE_OES, GL_COORD_REPLACE_OES, GL_TRUE);
    glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_REPLACE);
    glPointSize(20.0f * (GLfloat)self.contentScaleFactor);
    glVertexPointer(2, GL_FLOAT, 0, sprite);
    glDrawArrays(GL_POINTS, 0, 1);
    glDisable(GL_POINT_SPRITE_OES);
    glDisable(GL_TEXTURE_2D);
    glPopMatrix();
    glDisableClientState(GL_VERTEX_ARRAY);

    [_context presentRenderbuffer:GL_RENDERBUFFER_OES];
}

@end

#pragma mark - OpenGL ES 2.0 shaders

static GLuint Compile(GLenum kind, const char *source) {
    GLuint shader = glCreateShader(kind);
    glShaderSource(shader, 1, &source, NULL);
    glCompileShader(shader);
    GLint ok = 0;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char log[1024];
        glGetShaderInfoLog(shader, sizeof log, NULL, log);
        NSLog(@"shader: %s", log);
    }
    return shader;
}

static GLuint Program(const char *vs, const char *fs) {
    GLuint program = glCreateProgram();
    glAttachShader(program, Compile(GL_VERTEX_SHADER, vs));
    glAttachShader(program, Compile(GL_FRAGMENT_SHADER, fs));
    glBindAttribLocation(program, 0, "a_position");
    glBindAttribLocation(program, 1, "a_color");
    glLinkProgram(program);
    GLint ok = 0;
    glGetProgramiv(program, GL_LINK_STATUS, &ok);
    if (!ok) {
        char log[1024];
        glGetProgramInfoLog(program, sizeof log, NULL, log);
        NSLog(@"link: %s", log);
    }
    return program;
}

@interface ES2View : UIView
@end

@implementation ES2View {
    EAGLContext *_context;
    GLuint _framebuffer, _colorbuffer, _depthbuffer;
    GLuint _rings, _shaded, _sprites, _buffer;
}

+ (Class)layerClass {
    return [CAEAGLLayer class];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (_context == nil) {
        _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES2];
        self.contentScaleFactor = UIScreen.mainScreen.scale;
        self.layer.opaque = YES;
    }
    [EAGLContext setCurrentContext:_context];
    if (_framebuffer == 0) {
        glGenFramebuffers(1, &_framebuffer);
        glGenRenderbuffers(1, &_colorbuffer);
        glGenRenderbuffers(1, &_depthbuffer);
        [self makePrograms];
    }
    glBindFramebuffer(GL_FRAMEBUFFER, _framebuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, _colorbuffer);
    [_context renderbufferStorage:GL_RENDERBUFFER fromDrawable:(CAEAGLLayer *)self.layer];
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, _colorbuffer);
    GLint width, height;
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &height);
    glBindRenderbuffer(GL_RENDERBUFFER, _depthbuffer);
    glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH_COMPONENT16, width, height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, _depthbuffer);
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) {
        NSLog(@"framebuffer incomplete");
    }
    [self drawWidth:width height:height];
}

- (void)makePrograms {
    // Concentric rings, coloured by distance from the centre.
    _rings = Program(
        "attribute vec2 a_position;\n"
        "varying vec2 v_uv;\n"
        "void main() {\n"
        "  v_uv = a_position * 0.5 + 0.5;\n"
        "  gl_Position = vec4(a_position, 0.9, 1.0);\n"
        "}\n",
        "precision mediump float;\n"
        "varying vec2 v_uv;\n"
        "uniform vec2 u_aspect;\n"
        "uniform vec3 u_inner;\n"
        "uniform vec3 u_outer;\n"
        "void main() {\n"
        "  vec2 p = (v_uv - 0.5) * u_aspect;\n"
        "  float d = length(p);\n"
        "  float ring = step(0.5, fract(d * 6.0));\n"
        "  vec3 c = mix(u_inner, u_outer, clamp(d * 1.4, 0.0, 1.0));\n"
        "  gl_FragColor = vec4(c * (0.6 + 0.4 * ring), 1.0);\n"
        "}\n");
    // Vertex colours under a matrix, depth tested.
    _shaded = Program(
        "attribute vec4 a_position;\n"
        "attribute vec4 a_color;\n"
        "uniform mat4 u_mvp;\n"
        "varying lowp vec4 v_color;\n"
        "void main() {\n"
        "  v_color = a_color;\n"
        "  gl_Position = u_mvp * a_position;\n"
        "}\n",
        "varying lowp vec4 v_color;\n"
        "void main() { gl_FragColor = v_color; }\n");
    // Round points, each its own size (the colour's alpha, in points),
    // coloured by where in the point a pixel is: red across, green down.
    _sprites = Program(
        "attribute vec4 a_position;\n"
        "attribute vec4 a_color;\n"
        "uniform float u_scale;\n"
        "void main() {\n"
        "  gl_PointSize = a_color.a * u_scale;\n"
        "  gl_Position = vec4(a_position.xy, 0.0, 1.0);\n"
        "}\n",
        "precision mediump float;\n"
        "void main() {\n"
        "  vec2 p = gl_PointCoord - 0.5;\n"
        "  if (dot(p, p) > 0.25) discard;\n"
        "  gl_FragColor = vec4(gl_PointCoord, 1.0, 1.0);\n"
        "}\n");
    // Two overlapping triangles in one buffer: position (xyz) and colour.
    static const GLfloat data[] = {
        -0.8f, -0.6f, 0.2f, 1, 0.3f, 0.3f,
         0.6f, -0.5f, 0.2f, 1, 0.3f, 0.3f,
        -0.1f,  0.8f, 0.2f, 1, 0.3f, 0.3f,
        -0.6f,  0.6f, -0.2f, 0.3f, 1, 0.4f,
         0.8f,  0.5f, 0.6f, 0.3f, 1, 0.4f,
         0.1f, -0.8f, -0.2f, 0.3f, 1, 0.4f,
    };
    glGenBuffers(1, &_buffer);
    glBindBuffer(GL_ARRAY_BUFFER, _buffer);
    glBufferData(GL_ARRAY_BUFFER, sizeof data, data, GL_STATIC_DRAW);
}

- (void)drawWidth:(GLint)width height:(GLint)height {
    glViewport(0, 0, width, height);
    glClearColor(0, 0, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LEQUAL);

    float aspect = (float)width / (float)height;
    glUseProgram(_rings);
    glUniform2f(glGetUniformLocation(_rings, "u_aspect"), aspect, 1.0f);
    glUniform3f(glGetUniformLocation(_rings, "u_inner"), 1.0f, 0.8f, 0.3f);
    glUniform3f(glGetUniformLocation(_rings, "u_outer"), 0.2f, 0.3f, 0.7f);
    static const GLfloat quad[] = {-1, -1, 1, -1, -1, 1, 1, 1};
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, quad);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);

    // The triangles cross: depth testing decides which shows.
    glUseProgram(_shaded);
    GLKMatrix4 mvp = GLKMatrix4MakeScale(1.0f / aspect, 1.0f, 1.0f);
    glUniformMatrix4fv(glGetUniformLocation(_shaded, "u_mvp"), 1, GL_FALSE, mvp.m);
    glBindBuffer(GL_ARRAY_BUFFER, _buffer);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), (const void *)0);
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), (const void *)(3 * sizeof(GLfloat)));
    glDrawArrays(GL_TRIANGLES, 0, 6);
    glDisableVertexAttribArray(1);
    glBindBuffer(GL_ARRAY_BUFFER, 0);

    // A white outline, as a line loop with a constant colour.
    glDisable(GL_DEPTH_TEST);
    static const GLfloat outline[] = {-0.9f, -0.9f, 0, 0.9f, -0.9f, 0, 0.9f, 0.9f, 0, -0.9f, 0.9f, 0};
    glVertexAttrib4f(1, 1, 1, 1, 1);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 0, outline);
    glDrawArrays(GL_LINE_LOOP, 0, 4);

    // Round points of three sizes along the top.
    glUseProgram(_sprites);
    glUniform1f(glGetUniformLocation(_sprites, "u_scale"), (GLfloat)self.contentScaleFactor);
    static const GLfloat sprites[] = {
        -0.6f, 0.75f, 0, 0, 0, 10,
        -0.2f, 0.75f, 0, 0, 0, 18,
         0.4f, 0.70f, 0, 0, 0, 28,
    };
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), sprites);
    glEnableVertexAttribArray(1);
    glVertexAttribPointer(1, 4, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), sprites + 2);
    glDrawArrays(GL_POINTS, 0, 3);
    glDisableVertexAttribArray(1);

    const GLenum discard[] = {GL_DEPTH_ATTACHMENT};
    glDiscardFramebufferEXT(GL_FRAMEBUFFER, 1, discard);
    glBindRenderbuffer(GL_RENDERBUFFER, _colorbuffer);
    [_context presentRenderbuffer:GL_RENDERBUFFER];
}

@end

#pragma mark - GLKit

// A cube: six faces of two triangles, position and normal per vertex.
static const GLfloat CubeVertices[] = {
    // +x
     0.5f, -0.5f, -0.5f, 1, 0, 0,   0.5f,  0.5f, -0.5f, 1, 0, 0,   0.5f, -0.5f,  0.5f, 1, 0, 0,
     0.5f, -0.5f,  0.5f, 1, 0, 0,   0.5f,  0.5f, -0.5f, 1, 0, 0,   0.5f,  0.5f,  0.5f, 1, 0, 0,
    // +y
     0.5f,  0.5f, -0.5f, 0, 1, 0,  -0.5f,  0.5f, -0.5f, 0, 1, 0,   0.5f,  0.5f,  0.5f, 0, 1, 0,
     0.5f,  0.5f,  0.5f, 0, 1, 0,  -0.5f,  0.5f, -0.5f, 0, 1, 0,  -0.5f,  0.5f,  0.5f, 0, 1, 0,
    // -x
    -0.5f,  0.5f, -0.5f, -1, 0, 0, -0.5f, -0.5f, -0.5f, -1, 0, 0, -0.5f,  0.5f,  0.5f, -1, 0, 0,
    -0.5f,  0.5f,  0.5f, -1, 0, 0, -0.5f, -0.5f, -0.5f, -1, 0, 0, -0.5f, -0.5f,  0.5f, -1, 0, 0,
    // -y
    -0.5f, -0.5f, -0.5f, 0, -1, 0,  0.5f, -0.5f, -0.5f, 0, -1, 0, -0.5f, -0.5f,  0.5f, 0, -1, 0,
    -0.5f, -0.5f,  0.5f, 0, -1, 0,  0.5f, -0.5f, -0.5f, 0, -1, 0,  0.5f, -0.5f,  0.5f, 0, -1, 0,
    // +z
     0.5f,  0.5f,  0.5f, 0, 0, 1,  -0.5f,  0.5f,  0.5f, 0, 0, 1,   0.5f, -0.5f,  0.5f, 0, 0, 1,
     0.5f, -0.5f,  0.5f, 0, 0, 1,  -0.5f,  0.5f,  0.5f, 0, 0, 1,  -0.5f, -0.5f,  0.5f, 0, 0, 1,
    // -z
     0.5f, -0.5f, -0.5f, 0, 0, -1, -0.5f, -0.5f, -0.5f, 0, 0, -1,  0.5f,  0.5f, -0.5f, 0, 0, -1,
     0.5f,  0.5f, -0.5f, 0, 0, -1, -0.5f, -0.5f, -0.5f, 0, 0, -1, -0.5f,  0.5f, -0.5f, 0, 0, -1,
};

@interface CubeViewController : GLKViewController
@end

@implementation CubeViewController {
    EAGLContext *_context;
    GLKBaseEffect *_lit;
    GLKBaseEffect *_textured;
    GLKTextureInfo *_texture;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES2];
    GLKView *view = (GLKView *)self.view;
    view.context = _context;
    view.drawableDepthFormat = GLKViewDrawableDepthFormat24;
    [EAGLContext setCurrentContext:_context];
    self.preferredFramesPerSecond = 30;

    _lit = [[GLKBaseEffect alloc] init];
    _lit.light0.enabled = GL_TRUE;
    _lit.light0.diffuseColor = GLKVector4Make(1.0f, 0.45f, 0.35f, 1.0f);
    _lit.light0.position = GLKVector4Make(0.5f, 1.0f, 1.0f, 0.0f);
    _lit.lightModelAmbientColor = GLKVector4Make(0.25f, 0.25f, 0.3f, 1.0f);

    // A checkerboard drawn with Core Graphics, loaded through
    // GLKTextureLoader with its origin at the bottom left.
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(64, 64), YES, 1.0);
    [[UIColor whiteColor] setFill];
    UIRectFill(CGRectMake(0, 0, 64, 64));
    [[UIColor colorWithRed:0.2 green:0.6 blue:0.3 alpha:1] setFill];
    for (int y = 0; y < 4; y++) {
        for (int x = 0; x < 4; x++) {
            if ((x + y) % 2 == 0) {
                UIRectFill(CGRectMake(x * 16, y * 16, 16, 16));
            }
        }
    }
    [[UIColor redColor] setFill];
    UIRectFill(CGRectMake(0, 0, 16, 16));
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    NSError *error = nil;
    _texture = [GLKTextureLoader textureWithCGImage:image.CGImage
                                            options:@{GLKTextureLoaderOriginBottomLeft: @YES}
                                              error:&error];
    if (_texture == nil) {
        NSLog(@"texture: %@", error);
    }
    _textured = [[GLKBaseEffect alloc] init];
    _textured.texture2d0.name = _texture.name;
    _textured.texture2d0.envMode = GLKTextureEnvModeReplace;
}

- (void)update {
    float aspect = (float)fabs(self.view.bounds.size.width / self.view.bounds.size.height);
    GLKMatrix4 projection = GLKMatrix4MakePerspective(GLKMathDegreesToRadians(50.0f), aspect, 0.1f, 100.0f);
    // A fixed pose, so every frame is the same.
    GLKMatrix4 modelview = GLKMatrix4MakeTranslation(-0.9f, 0.0f, -3.5f);
    modelview = GLKMatrix4Rotate(modelview, GLKMathDegreesToRadians(30.0f), 1.0f, 0.0f, 0.0f);
    modelview = GLKMatrix4Rotate(modelview, GLKMathDegreesToRadians(-35.0f), 0.0f, 1.0f, 0.0f);
    _lit.transform.projectionMatrix = projection;
    _lit.transform.modelviewMatrix = modelview;
    _textured.transform.projectionMatrix = projection;
    _textured.transform.modelviewMatrix = GLKMatrix4MakeTranslation(1.0f, 0.0f, -3.5f);
}

- (void)glkView:(GLKView *)view drawInRect:(CGRect)rect {
    glClearColor(0.85f, 0.87f, 0.9f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_CULL_FACE);

    [_lit prepareToDraw];
    glEnableVertexAttribArray(GLKVertexAttribPosition);
    glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, 24, CubeVertices);
    glEnableVertexAttribArray(GLKVertexAttribNormal);
    glVertexAttribPointer(GLKVertexAttribNormal, 3, GL_FLOAT, GL_FALSE, 24, CubeVertices + 3);
    glDrawArrays(GL_TRIANGLES, 0, 36);
    glDisableVertexAttribArray(GLKVertexAttribNormal);

    static const GLfloat square[] = {-0.7f, -0.7f, 0, 0.7f, -0.7f, 0, -0.7f, 0.7f, 0, 0.7f, 0.7f, 0};
    static const GLfloat uv[] = {0, 0, 1, 0, 0, 1, 1, 1};
    [_textured prepareToDraw];
    glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, 0, square);
    glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
    glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, 0, uv);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
    glDisableVertexAttribArray(GLKVertexAttribTexCoord0);
}

@end

#pragma mark - The screen

@implementation ViewController

- (UILabel *)label:(NSString *)text y:(CGFloat)y {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(20, y, self.view.bounds.size.width - 40, 24)];
    label.text = text;
    label.font = [UIFont boldSystemFontOfSize:17];
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:label];
    return label;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    CGFloat width = self.view.bounds.size.width - 40;
    CGFloat height = 200;
    CGFloat y = 70;

    [self label:@"OpenGL ES 1.1" y:y];
    ES1View *es1 = [[ES1View alloc] initWithFrame:CGRectMake(20, y + 28, width, height)];
    [self.view addSubview:es1];
    y += height + 40;

    [self label:@"OpenGL ES 2.0" y:y];
    ES2View *es2 = [[ES2View alloc] initWithFrame:CGRectMake(20, y + 28, width, height)];
    [self.view addSubview:es2];
    y += height + 40;

    [self label:@"GLKit" y:y];
    CubeViewController *cube = [[CubeViewController alloc] init];
    [self addChildViewController:cube];
    cube.view.frame = CGRectMake(20, y + 28, width, height);
    [self.view addSubview:cube.view];
    [cube didMoveToParentViewController:self];
}

@end
