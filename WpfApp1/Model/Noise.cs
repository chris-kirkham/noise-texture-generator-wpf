//LOOK @: NOISE FUNCTIONS (shader)
//https://fragcoord.xyz/s/pxmcvnpc
//https://www.shadertoy.com/view/7X2SWW
//https://learn.microsoft.com/en-us/dotnet/api/system.windows.media.effects.shadereffect?view=windowsdesktop-10.0

using System;
using System.Collections.Generic;
using System.Drawing;
using System.Text;
using WpfApp1.Utils;

namespace WpfApp1.Model
{
    internal class Noise
    {
        private const int MaxSeed = 100;
        
        private int seedR;
        private int seedG;
        private int seedB;
        private Random randomR;
        private Random randomG;
        private Random randomB;

        private Perlin perlin;

        public bool UseBadHash { get; set; } = false;

        public Noise()
        {
            var seedRandom = new Random();
            seedR = seedRandom.Next(MaxSeed); //previously int.MaxValue
            seedG = seedRandom.Next(MaxSeed);
            seedB = seedRandom.Next(MaxSeed);
            randomR = new Random(seedR);
            randomG = new Random(seedG);
            randomB = new Random(seedB);

            perlin = new Perlin();  
        }

        public float Value(int x, int y)
        {
            throw new System.NotImplementedException();
        }

        public Color PerlinRGB(double x, double y, int maxValue)
        {
            //* 0.5 + 0.5 to remap from [-1, 1] to [0, 1]
            var r = (perlin.Noise(x, y, seedR) * 0.5) + 0.5;
            var g = (perlin.Noise(x, y, seedG) * 0.5) + 0.5;
            var b = (perlin.Noise(x, y, seedB) * 0.5) + 0.5;

            return Color.FromArgb((int)(r * maxValue), (int)(g * maxValue), (int)(b * maxValue));
        }

        public double Perlin(double x, double y)
        {
            //* 0.5 + 0.5 to remap from [-1, 1] to [0, 1]
            return (perlin.Noise(x, y) * 0.5) + 0.5;
        }

        //https://gamedev.stackexchange.com/questions/23625/how-do-you-generate-tileable-perlin-noise
        public float TileablePerlin(int x, int y, int period)
        {
            throw new System.NotImplementedException();
        }

        public float Voronoi(int x, int y)
        {
            throw new System.NotImplementedException();
        }

        public int White(int maxValue)
        {
            return randomR.Next(maxValue);
        }

        public int WhiteDeterministic(int x, int y, int maxValue, int seed)
        {
            return new Random(Hash(x, y, seed)).Next(maxValue + 1);
        }

        public int WhiteDeterministic(int x, int y, int maxValue)
        {
            return WhiteDeterministic(x, y, maxValue, seedR);
        }

        public Color WhiteDeterministicRGB(int x, int y, int maxValue)
        {
            return Color.FromArgb(
                WhiteDeterministic(x, y, maxValue, seedR),
                WhiteDeterministic(x, y, maxValue, seedG),
                WhiteDeterministic(x, y, maxValue, seedB)
            );
        }

        public float Pink(int x, int y)
        {
            throw new System.NotImplementedException();
        }

        private int Hash(int x, int y, int seed)
        {
            return UseBadHash ? BrokenCoordHash(x, y, seed) : WorkingCoordinateHash(x, y, seed);
        }

        private static int WorkingCoordinateHash(int x, int y, int offset)
        {
            return (x * 49157) + (y * 24593) + offset;
            //return (int)(49157 * x) | (int)y | offset;
            //return int.Parse(((int)x).ToString() + ((int)y).ToString()) | offset;
        }

        //bad 2D coordinate hash that produces interesting results!
        private static int BrokenCoordHash(int x, int y, int seed) //prev float x, float y - revert if results were more interesting with floats!!!!
        {
            return seed | x.GetHashCode() | y.GetHashCode();
        }
    }
}
