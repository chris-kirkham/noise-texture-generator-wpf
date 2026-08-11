
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace WpfApp1.Model
{
    class NoiseTexGenerator
    {
        public const double DPI = 96;
        public readonly PixelFormat pixelFormat = PixelFormats.Bgr32;

        private WriteableBitmap image;
        private Image imageUIElement;

        public NoiseLayer NoiseProps { get; private set; }

        private bool imageNeedsRegenerating = false;

        public int TexWidth { get; private set; }
        public int TexHeight { get; private set; }

        public NoiseTexGenerator(Image imageUIElement)
        {
            this.imageUIElement = imageUIElement;
            this.TexWidth = 512;
            this.TexHeight= 512;
            NoiseProps = new NoiseLayer();

            imageNeedsRegenerating = true;
            UpdateTexture();
        }
        
        public WriteableBitmap GetImage()
        {
            return image;
        }

        public void SetSizeX(int sizeX)
        {
            if(sizeX != this.TexWidth)
            {
                this.TexWidth = sizeX;
                imageNeedsRegenerating = true;
            }

            UpdateTexture();
        }

        public void SetSizeY(int sizeY)
        {
            if( sizeY != this.TexHeight)
            {
                this.TexHeight = sizeY;
                imageNeedsRegenerating = true;
            }

            UpdateTexture();
        }

        //TODO: convert to enum!
        public void SetNoiseType(NoiseTypes noiseType)
        {
            NoiseProps.NoiseType = noiseType;
            UpdateTexture();
        }

        public void SetNoiseOffsetX(double offset)
        {
            NoiseProps.offsetX = offset;
            UpdateTexture();
        }

        public void SetNoiseOffsetY(double offset)
        {
            NoiseProps.offsetY = offset;
            UpdateTexture();
        }

        public void SetNoiseScale(double scale)
        {
            NoiseProps.scale = scale;
            UpdateTexture();
        }

        public void SetNoiseIntensity(float intensity)
        {
            NoiseProps.intensity = intensity;
            UpdateTexture();
        }

        public void SetGreyscale(bool greyscale)
        {
            NoiseProps.greyscale = greyscale;
            UpdateTexture();
        }

        public void SetUseBadHash(bool useBadHash)
        {
            NoiseProps.UseBadHash = useBadHash;
            UpdateTexture();
        }

        //https://nerdparadise.com/programming/csharpimageediting
        private void UpdateTexture()
        {
            if(imageNeedsRegenerating)
            {
                image = new WriteableBitmap(TexWidth, TexHeight, DPI, DPI, pixelFormat, null);
                imageUIElement.Source = image;
                imageNeedsRegenerating = false;
            }

            uint[] pixels = new uint[TexWidth * TexHeight];
            int r, g, b;
            for (int x = 0; x < TexWidth; x++)
            {
                for (int y = 0; y < TexHeight; y++)
                {
                    var i = TexWidth * y + x;
                    /*
                    r = 255 * y / TexHeight;
                    g = 255 * (TexWidth - x) / TexWidth;
                    b = (int)NoiseProps.scale;

                    r *= (int)(NoiseProps.scale * 255f);
                    pixels[i] = (uint)((b << 24) + (g << 16) + (r << 8));
                    */

                    var col = NoiseProps.GetNoise(x, y);
                    //pixels[i] = (uint)((col.B << 24) + (col.G << 16) + (col.R << 8));
                    pixels[i] = (uint)col.ToArgb();
                }
            }

            image.WritePixels(new System.Windows.Int32Rect(0, 0, TexWidth, TexHeight), pixels, TexWidth * 4, 0);
        }
    }
}
